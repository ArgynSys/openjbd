package org.openjbd.app

import android.annotation.SuppressLint
import android.bluetooth.*
import android.content.Context
import android.os.Build
import java.io.ByteArrayOutputStream
import java.util.UUID
import java.util.concurrent.CompletableFuture
import java.util.concurrent.TimeUnit

@SuppressLint("MissingPermission")
class JbdBleClient(private val context: Context) {
    private var gatt: BluetoothGatt? = null
    private var writeChar: BluetoothGattCharacteristic? = null
    private var readChar: BluetoothGattCharacteristic? = null

    private val frameBuf = ByteArrayOutputStream()
    private var expectedLen: Int? = null
    private var pendingResponse: CompletableFuture<ByteArray>? = null
    private var connectFuture: CompletableFuture<Unit>? = null

    val isConnected: Boolean
        get() = gatt != null && writeChar != null

    fun connect(device: BluetoothDevice): CompletableFuture<Unit> {
        disconnect()
        val future = CompletableFuture<Unit>()
        connectFuture = future

        val cb = object : BluetoothGattCallback() {
            override fun onConnectionStateChange(g: BluetoothGatt, status: Int, newState: Int) {
                if (newState == BluetoothProfile.STATE_CONNECTED) {
                    g.discoverServices()
                } else if (newState == BluetoothProfile.STATE_DISCONNECTED) {
                    if (!future.isDone) future.completeExceptionally(RuntimeException("Disconnected ($status)"))
                    gatt = null
                }
            }

            override fun onServicesDiscovered(g: BluetoothGatt, status: Int) {
                val svc = g.getService(JbdProtocol.SERVICE_UUID) ?: g.getService(JbdProtocol.ALT_SERVICE_UUID)
                if (svc == null) {
                    future.completeExceptionally(RuntimeException("JBD service not found"))
                    return
                }
                if (svc.uuid == JbdProtocol.SERVICE_UUID) {
                    readChar = svc.getCharacteristic(JbdProtocol.READ_UUID)
                    writeChar = svc.getCharacteristic(JbdProtocol.WRITE_UUID)
                } else {
                    readChar = svc.getCharacteristic(JbdProtocol.ALT_CHAR_UUID)
                    writeChar = readChar
                }
                val rc = readChar
                if (rc == null || writeChar == null) {
                    future.completeExceptionally(RuntimeException("JBD characteristics missing"))
                    return
                }
                g.setCharacteristicNotification(rc, true)
                val cccd = rc.getDescriptor(JbdProtocol.CCCD_UUID)
                if (cccd != null) {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                        g.writeDescriptor(cccd, BluetoothGattDescriptor.ENABLE_NOTIFICATION_VALUE)
                    } else {
                        @Suppress("DEPRECATION")
                        cccd.value = BluetoothGattDescriptor.ENABLE_NOTIFICATION_VALUE
                        @Suppress("DEPRECATION")
                        g.writeDescriptor(cccd)
                    }
                } else {
                    future.complete(Unit)
                }
            }

            override fun onDescriptorWrite(g: BluetoothGatt, descriptor: BluetoothGattDescriptor, status: Int) {
                if (!future.isDone) future.complete(Unit)
            }

            @Deprecated("Deprecated in API 33")
            override fun onCharacteristicChanged(g: BluetoothGatt, characteristic: BluetoothGattCharacteristic) {
                @Suppress("DEPRECATION")
                handleNotify(characteristic.value ?: return)
            }

            override fun onCharacteristicChanged(
                g: BluetoothGatt,
                characteristic: BluetoothGattCharacteristic,
                value: ByteArray
            ) {
                handleNotify(value)
            }
        }

        gatt = device.connectGatt(context, false, cb, BluetoothDevice.TRANSPORT_LE)
        return future
    }

    private fun handleNotify(data: ByteArray) {
        val f = pendingResponse ?: return
        if (f.isDone || data.isEmpty()) return
        if (frameBuf.size() == 0) {
            if (data[0] != 0xDD.toByte()) return
        }
        frameBuf.write(data)
        val arr = frameBuf.toByteArray()
        if (arr.size >= 4 && expectedLen == null) {
            expectedLen = 7 + (arr[3].toInt() and 0xFF)
        }
        val exp = expectedLen
        if (exp != null && arr.size >= exp) {
            val frame = arr.copyOfRange(0, exp)
            frameBuf.reset()
            expectedLen = null
            f.complete(frame)
        }
    }

    @Synchronized
    fun request(rwMode: Int, cmd: Int, payload: ByteArray = ByteArray(0)): ByteArray {
        val g = gatt ?: throw IllegalStateException("Not connected")
        val wc = writeChar ?: throw IllegalStateException("Write char missing")
        frameBuf.reset()
        expectedLen = null
        val fut = CompletableFuture<ByteArray>()
        pendingResponse = fut
        val frame = JbdProtocol.buildFrame(rwMode, cmd, payload)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            g.writeCharacteristic(wc, frame, BluetoothGattCharacteristic.WRITE_TYPE_NO_RESPONSE)
        } else {
            @Suppress("DEPRECATION")
            wc.writeType = BluetoothGattCharacteristic.WRITE_TYPE_NO_RESPONSE
            @Suppress("DEPRECATION")
            wc.value = frame
            @Suppress("DEPRECATION")
            g.writeCharacteristic(wc)
        }

        val raw = fut.get(3, TimeUnit.SECONDS)
        val (respCmd, status, respPayload) = JbdProtocol.verifyResponse(raw)
        require(respCmd == cmd) { "Unexpected cmd" }
        require(status == 0) { "BMS error status $status" }
        return respPayload
    }

    fun disconnect() {
        gatt?.disconnect()
        gatt?.close()
        gatt = null
        writeChar = null
        readChar = null
    }
}
