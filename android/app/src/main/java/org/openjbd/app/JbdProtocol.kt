package org.openjbd.app

import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.util.UUID

object JbdProtocol {
    val SERVICE_UUID: UUID = UUID.fromString("0000ff00-0000-1000-8000-00805f9b34fb")
    val READ_UUID: UUID = UUID.fromString("0000ff01-0000-1000-8000-00805f9b34fb")
    val WRITE_UUID: UUID = UUID.fromString("0000ff02-0000-1000-8000-00805f9b34fb")

    val ALT_SERVICE_UUID: UUID = UUID.fromString("0000ffe0-0000-1000-8000-00805f9b34fb")
    val ALT_CHAR_UUID: UUID = UUID.fromString("0000ffe1-0000-1000-8000-00805f9b34fb")
    val CCCD_UUID: UUID = UUID.fromString("00002902-0000-1000-8000-00805f9b34fb")

    private val PROTECTION_NAMES = listOf(
        "Cell Overvoltage", "Cell Undervoltage", "Pack Overvoltage", "Pack Undervoltage",
        "Charge Overtemp", "Charge Lowtemp", "Discharge Overtemp", "Discharge Lowtemp",
        "Charge Overcurrent", "Discharge Overcurrent", "Short Circuit", "IC Error",
        "Software Lock MOS"
    )

    data class BasicInfo(
        val voltageV: Double,
        val currentA: Double,
        val remainingAh: Double,
        val nominalAh: Double,
        val cycles: Int,
        val rsoc: Int,
        val chargeMosOn: Boolean,
        val dischargeMosOn: Boolean,
        val cellCount: Int,
        val tempsC: List<Double>,
        val protections: List<String>,
        val balanceCells: List<Int>,
        val swVersion: String
    )

    fun buildFrame(rwMode: Int, cmd: Int, payload: ByteArray = ByteArray(0)): ByteArray {
        val sum = payload.sumOf { it.toInt() and 0xFF } + payload.size + (cmd and 0xFF)
        val crc = (sum.inv() + 1) and 0xFFFF
        val out = ByteArray(7 + payload.size)
        out[0] = 0xDD.toByte()
        out[1] = rwMode.toByte()
        out[2] = cmd.toByte()
        out[3] = payload.size.toByte()
        System.arraycopy(payload, 0, out, 4, payload.size)
        out[4 + payload.size] = ((crc shr 8) and 0xFF).toByte()
        out[5 + payload.size] = (crc and 0xFF).toByte()
        out[6 + payload.size] = 0x77
        return out
    }

    fun verifyResponse(frame: ByteArray): Triple<Int, Int, ByteArray> {
        require(frame.size >= 7 && frame[0] == 0xDD.toByte() && frame.last() == 0x77.toByte()) {
            "Invalid JBD frame"
        }
        val cmd = frame[1].toInt() and 0xFF
        val status = frame[2].toInt() and 0xFF
        val len = frame[3].toInt() and 0xFF
        require(frame.size == 7 + len) { "Length mismatch" }
        val payload = frame.copyOfRange(4, 4 + len)
        val expectedCrc = ((payload.sumOf { it.toInt() and 0xFF } + len + status).inv() + 1) and 0xFFFF
        val actualCrc = ((frame[4 + len].toInt() and 0xFF) shl 8) or (frame[5 + len].toInt() and 0xFF)
        require(expectedCrc == actualCrc) { "CRC mismatch" }
        return Triple(cmd, status, payload)
    }

    fun parseBasicInfo(p: ByteArray): BasicInfo {
        val buf = ByteBuffer.wrap(p).order(ByteOrder.BIG_ENDIAN)
        val vRaw = buf.short.toInt() and 0xFFFF
        val cRaw = buf.short.toInt()
        val remRaw = buf.short.toInt() and 0xFFFF
        val nomRaw = buf.short.toInt() and 0xFFFF
        val cycles = buf.short.toInt() and 0xFFFF
        buf.short // date
        val balLow = buf.short.toInt() and 0xFFFF
        val balHigh = buf.short.toInt() and 0xFFFF
        val protRaw = buf.short.toInt() and 0xFFFF
        val swRaw = buf.get().toInt() and 0xFF
        val rsoc = buf.get().toInt() and 0xFF
        val fet = buf.get().toInt() and 0xFF
        val cells = buf.get().toInt() and 0xFF
        val ntcCount = buf.get().toInt() and 0xFF

        val temps = mutableListOf<Double>()
        for (i in 0 until ntcCount) {
            if (buf.remaining() >= 2) {
                val rawT = buf.short.toInt() and 0xFFFF
                temps.add((rawT - 2731) / 10.0)
            }
        }
        val balMask = (balHigh shl 16) or balLow
        val balCells = (0 until cells).filter { ((balMask shr it) and 1) == 1 }.map { it + 1 }
        val prots = PROTECTION_NAMES.filterIndexed { idx, _ -> ((protRaw shr idx) and 1) == 1 }
        val swHex = swRaw.toString(16).padStart(2, '0')

        return BasicInfo(
            voltageV = vRaw / 100.0,
            currentA = cRaw / 100.0,
            remainingAh = remRaw / 100.0,
            nominalAh = nomRaw / 100.0,
            cycles = cycles,
            rsoc = rsoc,
            chargeMosOn = (fet and 0x01) != 0,
            dischargeMosOn = (fet and 0x02) != 0,
            cellCount = cells,
            tempsC = temps,
            protections = prots,
            balanceCells = balCells,
            swVersion = "${swHex[0]}.${swHex.substring(1)}"
        )
    }

    fun parseCells(p: ByteArray): List<Double> {
        val buf = ByteBuffer.wrap(p).order(ByteOrder.BIG_ENDIAN)
        val out = mutableListOf<Double>()
        while (buf.remaining() >= 2) {
            out.add((buf.short.toInt() and 0xFFFF) / 1000.0)
        }
        return out
    }
}
