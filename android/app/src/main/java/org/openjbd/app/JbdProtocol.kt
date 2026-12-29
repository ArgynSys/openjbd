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

    enum class Codec { U16, S16, MV10, CA10, SCA10, TEMP_K10, TENTHS, BITMASK16 }

    data class RegisterDef(
        val reg: Int,
        val key: String,
        val section: String,
        val unit: String,
        val codec: Codec,
        val minVal: Double,
        val maxVal: Double,
        val step: Double = 1.0
    )

    val EEPROM_BATCHES = listOf(
        0 to 4,
        6 to 2,
        8 to 8,
        16 to 16,
        34 to 6,
        44 to 12,
        106 to 8,
        121 to 2
    )

    val EEPROM_REGISTERS = listOf(
        // System (General)
        RegisterDef(31, "cell_series", "System", "S", Codec.U16, 3.0, 30.0, 1.0),
        RegisterDef(28, "shunt_mohm", "System", "mΩ", Codec.TENTHS, 0.1, 5.0, 0.1),
        RegisterDef(121, "idle_current_ma", "System", "mA", Codec.U16, 50.0, 5000.0, 10.0),
        RegisterDef(122, "sleep_time_s", "System", "s", Codec.U16, 10.0, 255.0, 1.0),
        RegisterDef(113, "cap_interval_s", "System", "s", Codec.U16, 600.0, 65535.0, 10.0),
        RegisterDef(7, "cycle_count", "System", "cycles", Codec.U16, 0.0, 65535.0, 1.0),
        RegisterDef(6, "serial_number", "System", "", Codec.U16, 0.0, 65535.0, 1.0),

        // Protection - Voltage
        RegisterDef(16, "pack_ovp_v", "Protection", "V", Codec.MV10, 10.0, 120.0, 0.01),
        RegisterDef(17, "pack_ovp_rel_v", "Protection", "V", Codec.MV10, 10.0, 120.0, 0.01),
        RegisterDef(18, "pack_uvp_v", "Protection", "V", Codec.MV10, 5.0, 120.0, 0.01),
        RegisterDef(19, "pack_uvp_rel_v", "Protection", "V", Codec.MV10, 5.0, 120.0, 0.01),
        RegisterDef(20, "cell_ovp_mv", "Protection", "mV", Codec.U16, 2000.0, 4500.0, 1.0),
        RegisterDef(21, "cell_ovp_rel_mv", "Protection", "mV", Codec.U16, 2000.0, 4500.0, 1.0),
        RegisterDef(22, "cell_uvp_mv", "Protection", "mV", Codec.U16, 1500.0, 4000.0, 1.0),
        RegisterDef(23, "cell_uvp_rel_mv", "Protection", "mV", Codec.U16, 1500.0, 4000.0, 1.0),
        RegisterDef(38, "cell_ovp2_mv", "Protection", "mV", Codec.U16, 2000.0, 4600.0, 1.0),
        RegisterDef(39, "cell_uvp2_mv", "Protection", "mV", Codec.U16, 1500.0, 4000.0, 1.0),
        RegisterDef(48, "pack_uvp_delay_s", "Protection", "s", Codec.U16, 0.0, 255.0, 1.0),
        RegisterDef(49, "pack_ovp_delay_s", "Protection", "s", Codec.U16, 0.0, 255.0, 1.0),
        RegisterDef(50, "cell_uvp_delay_s", "Protection", "s", Codec.U16, 0.0, 255.0, 1.0),
        RegisterDef(51, "cell_ovp_delay_s", "Protection", "s", Codec.U16, 0.0, 255.0, 1.0),

        // Current
        RegisterDef(24, "chg_oc_a", "Current", "A", Codec.CA10, 0.1, 500.0, 0.1),
        RegisterDef(52, "chg_oc_delay_s", "Current", "s", Codec.U16, 0.0, 255.0, 1.0),
        RegisterDef(53, "chg_oc_rel_s", "Current", "s", Codec.U16, 0.0, 255.0, 1.0),
        RegisterDef(25, "dsg_oc_a", "Current", "A", Codec.SCA10, -500.0, 500.0, 0.1),
        RegisterDef(54, "dsg_oc_delay_s", "Current", "s", Codec.U16, 0.0, 255.0, 1.0),
        RegisterDef(55, "dsg_oc_rel_s", "Current", "s", Codec.U16, 0.0, 255.0, 1.0),

        // Temperature
        RegisterDef(8, "chg_ot_c", "Temperature", "°C", Codec.TEMP_K10, -40.0, 120.0, 0.5),
        RegisterDef(9, "chg_ot_rel_c", "Temperature", "°C", Codec.TEMP_K10, -40.0, 120.0, 0.5),
        RegisterDef(45, "chg_ot_delay_s", "Temperature", "s", Codec.U16, 0.0, 255.0, 1.0),
        RegisterDef(10, "chg_lt_c", "Temperature", "°C", Codec.TEMP_K10, -40.0, 80.0, 0.5),
        RegisterDef(11, "chg_lt_rel_c", "Temperature", "°C", Codec.TEMP_K10, -40.0, 80.0, 0.5),
        RegisterDef(44, "chg_lt_delay_s", "Temperature", "s", Codec.U16, 0.0, 255.0, 1.0),
        RegisterDef(12, "dsg_ot_c", "Temperature", "°C", Codec.TEMP_K10, -40.0, 120.0, 0.5),
        RegisterDef(13, "dsg_ot_rel_c", "Temperature", "°C", Codec.TEMP_K10, -40.0, 120.0, 0.5),
        RegisterDef(47, "dsg_ot_delay_s", "Temperature", "s", Codec.U16, 0.0, 255.0, 1.0),
        RegisterDef(14, "dsg_lt_c", "Temperature", "°C", Codec.TEMP_K10, -40.0, 80.0, 0.5),
        RegisterDef(15, "dsg_lt_rel_c", "Temperature", "°C", Codec.TEMP_K10, -40.0, 80.0, 0.5),
        RegisterDef(46, "dsg_lt_delay_s", "Temperature", "s", Codec.U16, 0.0, 255.0, 1.0),

        // Balance
        RegisterDef(26, "bal_start_mv", "Balance", "mV", Codec.U16, 2000.0, 4500.0, 1.0),
        RegisterDef(27, "bal_delta_mv", "Balance", "mV", Codec.U16, 1.0, 500.0, 1.0),

        // Capacity & SOC curve
        RegisterDef(0, "design_cap_ah", "Capacity", "Ah", Codec.CA10, 0.1, 650.0, 0.1),
        RegisterDef(1, "cycle_cap_ah", "Capacity", "Ah", Codec.CA10, 0.1, 650.0, 0.1),
        RegisterDef(2, "full_chg_mv", "Capacity", "mV", Codec.U16, 2500.0, 4500.0, 1.0),
        RegisterDef(3, "eod_mv", "Capacity", "mV", Codec.U16, 2000.0, 4000.0, 1.0),
        RegisterDef(106, "cap_90_mv", "Capacity", "mV", Codec.U16, 2000.0, 4500.0, 1.0),
        RegisterDef(34, "cap_80_mv", "Capacity", "mV", Codec.U16, 2000.0, 4500.0, 1.0),
        RegisterDef(107, "cap_70_mv", "Capacity", "mV", Codec.U16, 2000.0, 4500.0, 1.0),
        RegisterDef(35, "cap_60_mv", "Capacity", "mV", Codec.U16, 2000.0, 4500.0, 1.0),
        RegisterDef(108, "cap_50_mv", "Capacity", "mV", Codec.U16, 2000.0, 4500.0, 1.0),
        RegisterDef(36, "cap_40_mv", "Capacity", "mV", Codec.U16, 2000.0, 4500.0, 1.0),
        RegisterDef(109, "cap_30_mv", "Capacity", "mV", Codec.U16, 2000.0, 4500.0, 1.0),
        RegisterDef(37, "cap_20_mv", "Capacity", "mV", Codec.U16, 2000.0, 4500.0, 1.0),
        RegisterDef(110, "cap_10_mv", "Capacity", "mV", Codec.U16, 2000.0, 4500.0, 1.0),

        // Flags
        RegisterDef(29, "function_config", "Flags", "hex", Codec.BITMASK16, 0.0, 65535.0, 1.0),
        RegisterDef(30, "ntc_config", "Flags", "hex", Codec.BITMASK16, 0.0, 65535.0, 1.0)
    )

    val FUNCTION_BITS = listOf(
        0 to "switch_en",
        1 to "load_en",
        2 to "balance_en",
        3 to "chg_balance",
        4 to "led_en",
        5 to "led_num_en",
        6 to "fcc_en",
        7 to "rtc_en",
        8 to "shake_en",
        9 to "gps_en",
        10 to "beep_en"
    )

    fun decodeRegister(r: RegisterDef, rawU16: Int): Double = when (r.codec) {
        Codec.U16, Codec.BITMASK16 -> rawU16.toDouble()
        Codec.S16 -> rawU16.toShort().toDouble()
        Codec.MV10, Codec.CA10 -> Math.round((rawU16 / 100.0) * 100.0) / 100.0
        Codec.SCA10 -> Math.round((rawU16.toShort().toDouble() / 100.0) * 100.0) / 100.0
        Codec.TEMP_K10 -> Math.round(((rawU16 - 2731) / 10.0) * 10.0) / 10.0
        Codec.TENTHS -> Math.round((rawU16 / 10.0) * 10.0) / 10.0
    }

    fun encodeRegister(r: RegisterDef, value: Double): Int = when (r.codec) {
        Codec.U16, Codec.BITMASK16 -> Math.round(value).toInt() and 0xFFFF
        Codec.S16 -> Math.round(value).toInt().toShort().toInt() and 0xFFFF
        Codec.MV10, Codec.CA10 -> Math.round(value * 100.0).toInt() and 0xFFFF
        Codec.SCA10 -> Math.round(value * 100.0).toInt().toShort().toInt() and 0xFFFF
        Codec.TEMP_K10 -> Math.round(value * 10.0 + 2731.0).toInt() and 0xFFFF
        Codec.TENTHS -> Math.round(value * 10.0).toInt() and 0xFFFF
    }
}
