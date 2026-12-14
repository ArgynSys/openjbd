package org.openjbd.app

import android.Manifest
import android.annotation.SuppressLint
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothManager
import android.bluetooth.le.ScanCallback
import android.bluetooth.le.ScanResult
import android.content.pm.PackageManager
import android.graphics.Color
import android.graphics.Typeface
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.ViewGroup
import android.widget.*
import androidx.activity.result.contract.ActivityResultContracts
import androidx.appcompat.app.AppCompatActivity
import androidx.core.content.ContextCompat
import java.util.concurrent.Executors

@SuppressLint("MissingPermission")
class MainActivity : AppCompatActivity() {
    private lateinit var ble: JbdBleClient
    private val io = Executors.newSingleThreadExecutor()
    private val ui = Handler(Looper.getMainLooper())
    private val devices = mutableListOf<BluetoothDevice>()
    private lateinit var spinner: Spinner
    private lateinit var summaryText: TextView
    private lateinit var cellsText: TextView
    private lateinit var chgBtn: Button
    private lateinit var dsgBtn: Button
    private var lastBasic: JbdProtocol.BasicInfo? = null

    private val permLauncher = registerForActivityResult(
        ActivityResultContracts.RequestMultiplePermissions()
    ) { startScan() }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        ble = JbdBleClient(this)

        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setBackgroundColor(Color.parseColor("#0D1117"))
            setPadding(32, 48, 32, 32)
        }

        val title = TextView(this).apply {
            text = "⚡ OpenJBD (FOSS)"
            textSize = 22f
            setTextColor(Color.WHITE)
            setTypeface(null, Typeface.BOLD)
        }
        root.addView(title)

        val scanRow = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            setPadding(0, 20, 0, 12)
        }
        val scanBtn = Button(this).apply {
            text = "Scan BLE"
            setOnClickListener { ensurePermissionsAndScan() }
        }
        spinner = Spinner(this).apply {
            layoutParams = LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f)
        }
        val connBtn = Button(this).apply {
            text = "Connect"
            setOnClickListener { connectSelected() }
        }
        scanRow.addView(scanBtn)
        scanRow.addView(spinner)
        scanRow.addView(connBtn)
        root.addView(scanRow)

        val mosRow = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            setPadding(0, 8, 0, 16)
        }
        chgBtn = Button(this).apply {
            text = "CHG: --"
            setOnClickListener { toggleMos(1) }
        }
        dsgBtn = Button(this).apply {
            text = "DSG: --"
            setOnClickListener { toggleMos(0) }
        }
        val refreshBtn = Button(this).apply {
            text = "Refresh"
            setOnClickListener { refreshTelemetry() }
        }
        mosRow.addView(chgBtn)
        mosRow.addView(dsgBtn)
        mosRow.addView(refreshBtn)
        root.addView(mosRow)

        summaryText = TextView(this).apply {
            text = "Tap Scan BLE to find your JBD BMS."
            textSize = 15f
            setTextColor(Color.parseColor("#E6EDF3"))
            typeface = Typeface.MONOSPACE
            setPadding(0, 8, 0, 16)
        }
        root.addView(summaryText)

        val scroll = ScrollView(this)
        cellsText = TextView(this).apply {
            textSize = 14f
            setTextColor(Color.parseColor("#8B949E"))
            typeface = Typeface.MONOSPACE
        }
        scroll.addView(cellsText)
        root.addView(scroll, LinearLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f
        ))

        setContentView(root)
    }

    private fun ensurePermissionsAndScan() {
        val perms = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            arrayOf(Manifest.permission.BLUETOOTH_SCAN, Manifest.permission.BLUETOOTH_CONNECT)
        } else {
            arrayOf(Manifest.permission.ACCESS_FINE_LOCATION)
        }
        val missing = perms.filter {
            ContextCompat.checkSelfPermission(this, it) != PackageManager.PERMISSION_GRANTED
        }
        if (missing.isNotEmpty()) {
            permLauncher.launch(missing.toTypedArray())
        } else {
            startScan()
        }
    }

    private fun startScan() {
        val mgr = getSystemService(BluetoothManager::class.java)
        val scanner = mgr?.adapter?.bluetoothLeScanner ?: return
        devices.clear()
        val labels = mutableListOf<String>()
        val cb = object : ScanCallback() {
            override fun onScanResult(callbackType: Int, result: ScanResult) {
                val dev = result.device
                if (devices.none { it.address == dev.address }) {
                    val uuids = result.scanRecord?.serviceUuids?.map { it.uuid } ?: emptyList()
                    val isJbd = uuids.contains(JbdProtocol.SERVICE_UUID) || uuids.contains(JbdProtocol.ALT_SERVICE_UUID)
                    if (isJbd || !dev.name.isNullOrBlank()) {
                        devices.add(dev)
                        labels.add("${if (isJbd) "[JBD] " else ""}${dev.name ?: "(unnamed)"} (${dev.address})")
                        ui.post {
                            spinner.adapter = ArrayAdapter(
                                this@MainActivity,
                                android.R.layout.simple_spinner_dropdown_item,
                                labels
                            )
                        }
                    }
                }
            }
        }
        scanner.startScan(cb)
        summaryText.text = "Scanning BLE (4s)..."
        ui.postDelayed({ scanner.stopScan(cb) }, 4000)
    }

    private fun connectSelected() {
        val idx = spinner.selectedItemPosition
        if (idx < 0 || idx >= devices.size) return
        val dev = devices[idx]
        summaryText.text = "Connecting to ${dev.address}..."
        io.execute {
            try {
                ble.connect(dev).get()
                refreshTelemetry()
            } catch (e: Exception) {
                ui.post { summaryText.text = "Connect failed: ${e.message}" }
            }
        }
    }

    private fun refreshTelemetry() {
        io.execute {
            try {
                val basic = JbdProtocol.parseBasicInfo(ble.request(0xA5, 0x03))
                val cells = JbdProtocol.parseCells(ble.request(0xA5, 0x04))
                lastBasic = basic
                val minV = cells.minOrNull() ?: 0.0
                val maxV = cells.maxOrNull() ?: 0.0
                val deltaMv = (maxV - minV) * 1000.0
                ui.post {
                    chgBtn.text = "CHG: ${if (basic.chargeMosOn) "ON" else "OFF"}"
                    dsgBtn.text = "DSG: ${if (basic.dischargeMosOn) "ON" else "OFF"}"
                    summaryText.text = buildString {
                        appendLine("Voltage: ${"%.2f".format(basic.voltageV)} V | Current: ${"%.2f".format(basic.currentA)} A")
                        appendLine("SOC: ${basic.rsoc}% (${"%.2f".format(basic.remainingAh)}/${"%.2f".format(basic.nominalAh)} Ah) | Cycles: ${basic.cycles}")
                        appendLine("Temps: ${basic.tempsC.joinToString { "${"%.1f".format(it)}°C" }}")
                        appendLine("Protect: ${if (basic.protections.isEmpty()) "OK" else basic.protections.joinToString()}")
                        append("Cells (${cells.size}S): min=${"%.3f".format(minV)}V max=${"%.3f".format(maxV)}V Δ=${"%.1f".format(deltaMv)}mV")
                    }
                    cellsText.text = cells.mapIndexed { i, v ->
                        val bal = if (basic.balanceCells.contains(i + 1)) " [BAL]" else ""
                        "C%02d: %.3f V%s".format(i + 1, v, bal)
                    }.joinToString("\n")
                }
            } catch (e: Exception) {
                ui.post { summaryText.text = "Read error: ${e.message}" }
            }
        }
    }

    private fun toggleMos(target: Int) {
        val cur = lastBasic ?: return
        val currentlyOn = if (target == 1) cur.chargeMosOn else cur.dischargeMosOn
        val stateByte = if (currentlyOn) 1 else 0
        io.execute {
            try {
                ble.request(0x5A, 0xFB, byteArrayOf(target.toByte(), stateByte.toByte()))
                refreshTelemetry()
            } catch (e: Exception) {
                ui.post { summaryText.text = "MOSFET error: ${e.message}" }
            }
        }
    }

    override fun onDestroy() {
        super.onDestroy()
        ble.disconnect()
        io.shutdownNow()
    }
}
