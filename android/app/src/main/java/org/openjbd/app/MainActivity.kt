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
import android.text.Editable
import android.text.InputType
import android.text.TextWatcher
import android.view.View
import android.view.ViewGroup
import android.widget.*
import androidx.activity.result.contract.ActivityResultContracts
import androidx.appcompat.app.AlertDialog
import androidx.appcompat.app.AppCompatActivity
import androidx.core.content.ContextCompat
import java.util.concurrent.Executors

@SuppressLint("MissingPermission")
class MainActivity : AppCompatActivity() {
    private lateinit var ble: JbdBleClient
    private val io = Executors.newSingleThreadExecutor()
    private val ui = Handler(Looper.getMainLooper())
    private val devices = mutableListOf<BluetoothDevice>()

    private var lang: String = JbdI18n.defaultLang()
    private var lastBasic: JbdProtocol.BasicInfo? = null
    private var lastCells: List<Double> = emptyList()
    private var rawEeprom: MutableMap<Int, Int> = mutableMapOf()
    private val dirtyRegs: MutableMap<Int, Int> = mutableMapOf()
    private var currentSection: String = "System"

    private lateinit var langSpinner: Spinner
    private lateinit var scanBtn: Button
    private lateinit var connBtn: Button
    private lateinit var spinner: Spinner
    private lateinit var tabMonitorBtn: Button
    private lateinit var tabSettingsBtn: Button
    private lateinit var monitorPane: LinearLayout
    private lateinit var settingsPane: LinearLayout

    private lateinit var chgBtn: Button
    private lateinit var dsgBtn: Button
    private lateinit var refreshBtn: Button
    private lateinit var summaryText: TextView
    private lateinit var cellsText: TextView

    private lateinit var readEepromBtn: Button
    private lateinit var saveEepromBtn: Button
    private lateinit var eepromStatusText: TextView
    private lateinit var sectionBar: LinearLayout
    private lateinit var settingsList: LinearLayout

    private val permLauncher = registerForActivityResult(
        ActivityResultContracts.RequestMultiplePermissions()
    ) { startScan() }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        ble = JbdBleClient(this)

        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setBackgroundColor(Color.BLACK)
            setPadding(28, 40, 28, 24)
        }

        // Header + Language switcher
        val headerRow = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = android.view.Gravity.CENTER_VERTICAL
        }
        val title = TextView(this).apply {
            text = "OpenJBD"
            textSize = 20f
            setTextColor(Color.parseColor("#D4B800"))
            setTypeface(null, Typeface.BOLD)
            layoutParams = LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f)
        }
        langSpinner = Spinner(this).apply {
            val labels = JbdI18n.LANGUAGES.map { it.second }
            adapter = ArrayAdapter(this@MainActivity, android.R.layout.simple_spinner_dropdown_item, labels)
            val idx = JbdI18n.LANGUAGES.indexOfFirst { it.first == lang }.coerceAtLeast(0)
            setSelection(idx)
            onItemSelectedListener = object : AdapterView.OnItemSelectedListener {
                override fun onItemSelected(parent: AdapterView<*>?, view: View?, pos: Int, id: Long) {
                    val newLang = JbdI18n.LANGUAGES[pos].first
                    if (newLang != lang) {
                        lang = newLang
                        applyLanguage()
                    }
                }
                override fun onNothingSelected(parent: AdapterView<*>?) {}
            }
        }
        headerRow.addView(title)
        headerRow.addView(langSpinner)
        root.addView(headerRow)

        // BLE Scan / Connect row
        val scanRow = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            setPadding(0, 14, 0, 10)
        }
        scanBtn = Button(this).apply { setOnClickListener { ensurePermissionsAndScan() } }
        spinner = Spinner(this).apply {
            layoutParams = LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f)
        }
        connBtn = Button(this).apply { setOnClickListener { connectSelected() } }
        scanRow.addView(scanBtn)
        scanRow.addView(spinner)
        scanRow.addView(connBtn)
        root.addView(scanRow)

        // Top-level Tabs (Monitor / BMS Settings)
        val tabRow = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            setPadding(0, 4, 0, 12)
        }
        tabMonitorBtn = Button(this).apply {
            layoutParams = LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f)
            setOnClickListener { switchTab(false) }
        }
        tabSettingsBtn = Button(this).apply {
            layoutParams = LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f)
            setOnClickListener { switchTab(true) }
        }
        tabRow.addView(tabMonitorBtn)
        tabRow.addView(tabSettingsBtn)
        root.addView(tabRow)

        // Monitor Pane
        monitorPane = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            layoutParams = LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f)
        }
        val mosRow = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            setPadding(0, 4, 0, 12)
        }
        chgBtn = Button(this).apply {
            text = "CHG: --"
            setOnClickListener { toggleMos(1) }
        }
        dsgBtn = Button(this).apply {
            text = "DSG: --"
            setOnClickListener { toggleMos(0) }
        }
        refreshBtn = Button(this).apply { setOnClickListener { refreshTelemetry() } }
        mosRow.addView(chgBtn)
        mosRow.addView(dsgBtn)
        mosRow.addView(refreshBtn)
        monitorPane.addView(mosRow)

        summaryText = TextView(this).apply {
            textSize = 14f
            setTextColor(Color.parseColor("#E0E0E0"))
            setBackgroundColor(Color.parseColor("#0A0A0A"))
            typeface = Typeface.MONOSPACE
            setPadding(20, 16, 20, 16)
        }
        monitorPane.addView(summaryText)

        val scrollCells = ScrollView(this)
        cellsText = TextView(this).apply {
            textSize = 14f
            setTextColor(Color.parseColor("#B8B8B8"))
            setBackgroundColor(Color.BLACK)
            typeface = Typeface.MONOSPACE
            setPadding(20, 12, 20, 12)
        }
        scrollCells.addView(cellsText)
        monitorPane.addView(scrollCells, LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f))
        root.addView(monitorPane)

        // Settings Pane
        settingsPane = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            visibility = View.GONE
            layoutParams = LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f)
        }
        val eepromBar = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            setPadding(0, 4, 0, 8)
        }
        readEepromBtn = Button(this).apply {
            layoutParams = LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f)
            setOnClickListener { readEeprom() }
        }
        saveEepromBtn = Button(this).apply {
            layoutParams = LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f)
            isEnabled = false
            setOnClickListener { confirmAndWriteEeprom() }
        }
        eepromBar.addView(readEepromBtn)
        eepromBar.addView(saveEepromBtn)
        settingsPane.addView(eepromBar)

        eepromStatusText = TextView(this).apply {
            textSize = 12f
            setTextColor(Color.parseColor("#8C8C8C"))
            setPadding(0, 0, 0, 8)
        }
        settingsPane.addView(eepromStatusText)

        val secScroll = HorizontalScrollView(this).apply {
            isHorizontalScrollBarEnabled = false
            setPadding(0, 0, 0, 8)
        }
        sectionBar = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }
        secScroll.addView(sectionBar)
        settingsPane.addView(secScroll)

        val settingsScroll = ScrollView(this)
        settingsList = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL }
        settingsScroll.addView(settingsList)
        settingsPane.addView(settingsScroll, LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f))
        root.addView(settingsPane)

        setContentView(root)
        applyLanguage()
        switchTab(false)
    }

    private fun switchTab(showSettings: Boolean) {
        monitorPane.visibility = if (showSettings) View.GONE else View.VISIBLE
        settingsPane.visibility = if (showSettings) View.VISIBLE else View.GONE
        tabMonitorBtn.alpha = if (showSettings) 0.6f else 1.0f
        tabSettingsBtn.alpha = if (showSettings) 1.0f else 0.6f
    }

    private fun applyLanguage() {
        scanBtn.text = JbdI18n.tr(lang, "scan")
        connBtn.text = JbdI18n.tr(lang, "connect")
        refreshBtn.text = JbdI18n.tr(lang, "refresh")
        tabMonitorBtn.text = JbdI18n.tr(lang, "tab_monitor")
        tabSettingsBtn.text = JbdI18n.tr(lang, "tab_settings")
        readEepromBtn.text = JbdI18n.tr(lang, "read_eeprom")
        saveEepromBtn.text = JbdI18n.tr(lang, "save_eeprom")
        if (lastBasic == null) {
            summaryText.text = JbdI18n.tr(lang, "tap_scan")
        } else {
            renderTelemetry()
        }
        rebuildSectionBar()
        renderSettingsSection()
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
        summaryText.text = JbdI18n.tr(lang, "scanning")
        ui.postDelayed({ scanner.stopScan(cb) }, 4000)
    }

    private fun connectSelected() {
        val idx = spinner.selectedItemPosition
        if (idx < 0 || idx >= devices.size) return
        val dev = devices[idx]
        summaryText.text = JbdI18n.tr(lang, "connecting").format(dev.address)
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
                lastCells = cells
                ui.post { renderTelemetry() }
            } catch (e: Exception) {
                ui.post { summaryText.text = "Read error: ${e.message}" }
            }
        }
    }

    private fun renderTelemetry() {
        val basic = lastBasic ?: return
        val cells = lastCells
        val minV = cells.minOrNull() ?: 0.0
        val maxV = cells.maxOrNull() ?: 0.0
        val deltaMv = (maxV - minV) * 1000.0
        chgBtn.text = "CHG: ${if (basic.chargeMosOn) "ON" else "OFF"}"
        dsgBtn.text = "DSG: ${if (basic.dischargeMosOn) "ON" else "OFF"}"
        val protStr = if (basic.protections.isEmpty()) {
            JbdI18n.tr(lang, "no_prot")
        } else {
            basic.protections.joinToString { JbdI18n.trProt(lang, it) }
        }
        summaryText.text = buildString {
            appendLine("U: ${"%.2f".format(basic.voltageV)} V | I: ${"%.2f".format(basic.currentA)} A")
            appendLine("SOC: ${basic.rsoc}% (${"%.2f".format(basic.remainingAh)}/${"%.2f".format(basic.nominalAh)} Ah) | ${basic.cycles}x")
            appendLine("T: ${basic.tempsC.joinToString { "${"%.1f".format(it)}°C" }}")
            appendLine("Status: $protStr")
            append("Cells (${cells.size}S): min=${"%.3f".format(minV)}V max=${"%.3f".format(maxV)}V Δ=${"%.1f".format(deltaMv)}mV")
        }
        cellsText.text = cells.mapIndexed { i, v ->
            val bal = if (basic.balanceCells.contains(i + 1)) " [BAL]" else ""
            "C%02d: %.3f V%s".format(i + 1, v, bal)
        }.joinToString("\n")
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

    private fun readEeprom() {
        if (!ble.isConnected) {
            eepromStatusText.text = JbdI18n.tr(lang, "tap_scan")
            return
        }
        readEepromBtn.isEnabled = false
        eepromStatusText.text = "..."
        io.execute {
            try {
                val regs = ble.readEeprom()
                ui.post {
                    rawEeprom.clear()
                    rawEeprom.putAll(regs)
                    dirtyRegs.clear()
                    saveEepromBtn.isEnabled = false
                    readEepromBtn.isEnabled = true
                    eepromStatusText.text = "${regs.size} regs loaded"
                    renderSettingsSection()
                }
            } catch (e: Exception) {
                ui.post {
                    readEepromBtn.isEnabled = true
                    eepromStatusText.text = "EEPROM read error: ${e.message}"
                }
            }
        }
    }

    private fun rebuildSectionBar() {
        sectionBar.removeAllViews()
        val sections = listOf("System", "Protection", "Current", "Temperature", "Balance", "Capacity", "Flags")
        for (sec in sections) {
            val btn = Button(this).apply {
                text = JbdI18n.tr(lang, "sec_$sec")
                textSize = 12f
                alpha = if (sec == currentSection) 1.0f else 0.6f
                setOnClickListener {
                    currentSection = sec
                    rebuildSectionBar()
                    renderSettingsSection()
                }
            }
            sectionBar.addView(btn)
        }
    }

    private fun renderSettingsSection() {
        settingsList.removeAllViews()
        if (rawEeprom.isEmpty()) return

        if (currentSection == "Flags") {
            val funcRaw = dirtyRegs[29] ?: rawEeprom[29] ?: 0
            val ntcRaw = dirtyRegs[30] ?: rawEeprom[30] ?: 0
            var curFunc = funcRaw
            var curNtc = ntcRaw

            for ((bit, key) in JbdProtocol.FUNCTION_BITS) {
                val (label, hint) = JbdI18n.trFunc(lang, key)
                val cb = CheckBox(this).apply {
                    text = label
                    setTextColor(Color.parseColor("#E0E0E0"))
                    isChecked = ((curFunc shr bit) and 1) == 1
                    setOnCheckedChangeListener { _, checked ->
                        curFunc = if (checked) curFunc or (1 shl bit) else curFunc and (1 shl bit).inv()
                        if (curFunc != (rawEeprom[29] ?: 0)) dirtyRegs[29] = curFunc else dirtyRegs.remove(29)
                        saveEepromBtn.isEnabled = dirtyRegs.isNotEmpty()
                    }
                }
                settingsList.addView(cb)
                if (hint.isNotEmpty()) {
                    settingsList.addView(TextView(this).apply {
                        text = hint
                        textSize = 11f
                        setTextColor(Color.parseColor("#888888"))
                        setPadding(36, 0, 8, 10)
                    })
                }
            }

            for (i in 0 until 8) {
                val cb = CheckBox(this).apply {
                    text = "NTC ${i + 1}"
                    setTextColor(Color.parseColor("#E0E0E0"))
                    isChecked = ((curNtc shr i) and 1) == 1
                    setOnCheckedChangeListener { _, checked ->
                        curNtc = if (checked) curNtc or (1 shl i) else curNtc and (1 shl i).inv()
                        if (curNtc != (rawEeprom[30] ?: 0)) dirtyRegs[30] = curNtc else dirtyRegs.remove(30)
                        saveEepromBtn.isEnabled = dirtyRegs.isNotEmpty()
                    }
                }
                settingsList.addView(cb)
            }

            settingsList.addView(TextView(this).apply {
                text = JbdI18n.tr(lang, "ntc_note")
                textSize = 12f
                setTextColor(Color.parseColor("#D4B800"))
                setPadding(8, 12, 8, 16)
            })
            return
        }

        val regs = JbdProtocol.EEPROM_REGISTERS.filter { it.section == currentSection }
        for (r in regs) {
            val raw = dirtyRegs[r.reg] ?: rawEeprom[r.reg] ?: continue
            val currentVal = JbdProtocol.decodeRegister(r, raw)
            val (label, hint) = JbdI18n.trReg(lang, r.key)

            val card = LinearLayout(this).apply {
                orientation = LinearLayout.VERTICAL
                setBackgroundColor(Color.parseColor("#0A0A0A"))
                setPadding(20, 14, 20, 14)
                val lp = LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT)
                lp.setMargins(0, 0, 0, 8)
                layoutParams = lp
            }

            val topRow = LinearLayout(this).apply {
                orientation = LinearLayout.HORIZONTAL
                gravity = android.view.Gravity.CENTER_VERTICAL
            }
            val nameView = TextView(this).apply {
                text = "$label${if (r.unit.isNotEmpty()) " (${r.unit})" else ""}"
                textSize = 14f
                setTextColor(Color.parseColor("#E0E0E0"))
                setTypeface(null, Typeface.BOLD)
                layoutParams = LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f)
            }
            val input = EditText(this).apply {
                val formatted = if (r.step >= 1.0) currentVal.toInt().toString() else currentVal.toString()
                setText(formatted)
                setTextColor(if (dirtyRegs.containsKey(r.reg)) Color.parseColor("#D4B800") else Color.WHITE)
                inputType = InputType.TYPE_CLASS_NUMBER or InputType.TYPE_NUMBER_FLAG_DECIMAL or InputType.TYPE_NUMBER_FLAG_SIGNED
                minWidth = 180
                addTextChangedListener(object : TextWatcher {
                    override fun beforeTextChanged(s: CharSequence?, start: Int, count: Int, after: Int) {}
                    override fun onTextChanged(s: CharSequence?, start: Int, before: Int, count: Int) {}
                    override fun afterTextChanged(s: Editable?) {
                        val parsed = s?.toString()?.toDoubleOrNull()
                        if (parsed == null || parsed < r.minVal || parsed > r.maxVal) {
                            setTextColor(Color.parseColor("#FF5555"))
                            return
                        }
                        val encoded = JbdProtocol.encodeRegister(r, parsed)
                        if (encoded != rawEeprom[r.reg]) {
                            dirtyRegs[r.reg] = encoded
                            setTextColor(Color.parseColor("#D4B800"))
                        } else {
                            dirtyRegs.remove(r.reg)
                            setTextColor(Color.WHITE)
                        }
                        saveEepromBtn.isEnabled = dirtyRegs.isNotEmpty()
                    }
                })
            }
            topRow.addView(nameView)
            topRow.addView(input)
            card.addView(topRow)

            if (hint.isNotEmpty()) {
                card.addView(TextView(this).apply {
                    text = hint
                    textSize = 12f
                    setTextColor(Color.parseColor("#888888"))
                    setPadding(0, 4, 0, 0)
                })
            }
            settingsList.addView(card)
        }
    }

    private fun confirmAndWriteEeprom() {
        if (dirtyRegs.isEmpty()) return
        AlertDialog.Builder(this)
            .setTitle(JbdI18n.tr(lang, "confirm_save_title"))
            .setMessage(JbdI18n.tr(lang, "confirm_save_body").format(dirtyRegs.size))
            .setPositiveButton(JbdI18n.tr(lang, "yes")) { _, _ ->
                saveEepromBtn.isEnabled = false
                val toWrite = dirtyRegs.toMap()
                io.execute {
                    try {
                        ble.writeEeprom(toWrite)
                        ui.post {
                            Toast.makeText(this, JbdI18n.tr(lang, "saved_ok"), Toast.LENGTH_SHORT).show()
                            readEeprom()
                        }
                    } catch (e: Exception) {
                        ui.post {
                            saveEepromBtn.isEnabled = true
                            eepromStatusText.text = "EEPROM write error: ${e.message}"
                        }
                    }
                }
            }
            .setNegativeButton(JbdI18n.tr(lang, "cancel"), null)
            .show()
    }

    override fun onDestroy() {
        super.onDestroy()
        ble.disconnect()
        io.shutdownNow()
    }
}
