import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";
import "./hypotheses_inc.tsp";

using Ebus;
using Ebus.Num;
using Ebus.Str;

namespace Wolf;

// --- Shared models of the oil automat WTC-OB, used by 08.w.ob.HW5103 only ---

// On the oil automat bit 7 of a fault-history code is set for a fault and clear for a warning,
// the opposite of the WTC-GB (_faultKind): a warning W12 read 0x0c on the tested boiler. On a
// second WTC-OB, faults F21, F23 and F43 decoded with bit 7 set, each in the phase its meaning
// implies (no flame in the safety time, a flame signal in prepurge, the fan in postpurge), and a
// warning W22 with it clear in flame stabilisation; not compared with that boiler's panel.
enum _oilFaultKind {
  warning: 0,
  fault: 1,
}

// Phases of info value i10 of the oil automat: 1 to 9 as the WTC-OB manual lists them (83314005
// p. 45). 0 is sent idle and 12 during a cutoff for warning W12, both seen in the status broadcast
// of the tested boiler only (12 once, followed by 9). Where the manual's term is the one of the
// WTC-GB list (_operatingPhase), the name is the same.
enum _oilOperatingPhase {
  BurnerOff: 0x00,
  StandbyCheckFan: 0x01,
  OilPreheating: 0x02,
  PrepurgePreignition: 0x03,
  SafetyTime: 0x04,
  PostIgnition: 0x05,
  FlameStabilisation: 0x06,
  ControlRelease: 0x07,
  PostPurge: 0x08,
  ForcedVenting: 0x09,
  Cutoff: 0x0c,
}

/** temperature, signed */
@unit("°C")
scalar oilTemp extends SCH;

/**
 * Fault-history entry of the oil automat, bytes 0 to 3 of the 16: the fault and the state of
 * the burner when it occurred.
 */
@inherit(memr)
model OilFaultHistoryEntry {
  /** fault number */
  Number: BI0_7;

  /** warning (W) or fault (F) */
  @values(_oilFaultKind)
  Kind: BI7;

  /** operating phase (info value i10) */
  @values(_oilOperatingPhase)
  OperatingPhase: UCH;

  /** burner load (info value i11) */
  @unit("kW")
  @divisor(2)
  Load: UCH;

  /** burner run time before the fault (info value i14); not available from 255 s */
  @unit("s")
  BurnerRunTime: UCH;
}

/**
 * Fault-history entry of the oil automat, bytes 4 to 15 of the 16: pressure, valves and
 * temperatures when the fault occurred. The last three bytes are reserve.
 */
@inherit(memr)
model OilFaultHistoryValues {
  /** combustion-chamber pressure (info value i16) */
  @unit("mbar")
  @divisor(10)
  CombustionChamberPressure: UCH;

  /** diverter valve (info value i20): 0 heating, otherwise hot water */
  DiverterValve: UCH;

  /** oil solenoid valves (info value i21) */
  SolenoidValves: UCH;

  /** flow temperature (info value i30) */
  SupplyTemp: oilTemp;

  /** flue gas temperature (info value i31) */
  FlueGasTemp: oilTemp;

  /** outside temperature (info value i33) */
  OutsideTemp: oilTemp;

  /** hot-water temperature (info value i34) */
  DHWTemp: oilTemp;

  /** combustion air temperature (info value i37) */
  CombustionAirTemp: oilTemp;

  /** burner starts since the previous fault */
  StartsSinceLastFault: UCH;

  @maxLength(3)
  ign1: IGN;
}

// Register and memory reads addressed to an oil boiler automat WTC-OB (ZZ 0x08 from the file
// name). Established on one WTC-OB 35-B that answers the scan with identification W, software
// 0520 and hardware 5103, a single boiler without system manager. HW5103 in the file name makes
// ebusd load this file for that hardware only: the WTC-GB automats (hardware 0501) keep
// 08.w.bc1.SW1104, and an automat with another hardware keeps what it got before. The status
// this boiler broadcasts (50 0A to 0xfe) has the ID and layout of KaStatus of the broadcast file,
// whose field names describe the WTC-GB under a system manager; Status below decodes it with the
// meaning of each byte on this boiler and takes it from KaStatus where this file is loaded. Evidence:
// wtc-ob-third-party-reads, oil-series-vendor-table for where the vendor tool reads each
// parameter, wtc-ob-history-statistics for the statistics and the fault history, and
// wtc-ob-xram-reads for the XRAM block.
namespace ob {
  /** power */
  @unit("kW")
  @divisor(10)
  scalar power10 extends UIN;

  /** pressure */
  @unit("bar")
  @divisor(10)
  scalar pressure10 extends UIN;

  /** flow temperature (info value i30) */
  @Ebus.example("value 63.0", "50 22 28 0d 00", "76 02")
  model SupplyTemp is Wolf.SupplyTemp;

  /** return temperature (info value i36) */
  @Ebus.example("value 37.0", "50 22 24 16 00", "72 01")
  model ReturnTemp is Wolf.ReturnTemp;

  // --- Info values and status registers (50 22), read only ---
  // The register numbers the reporter polls with an own definition, each compared with the
  // panel; the temperatures are the registers the WTC-GB answers for the same info values.

  /** burner load (info value i11) */
  @ext(0xd8, 0x50, 0x10)
  @Ebus.example(
    "burner at stage 1; the panel read 0 after the burner stopped",
    "50 22 d8 50 10",
    "ff 00"
  )
  model Load is CrcRead<power10>;

  /** outside temperature, weighted over time (info value i12) */
  @Ebus.example("panel 9 (whole degrees)", "50 22 7e 0c 0a", "60 00")
  model OutsideWeightedTemp is Wolf.OutsideWeightedTemp;

  /** flow setpoint (info value i13) */
  @Ebus.example("panel 49", "50 22 b8 02 00", "ea 01")
  model HeatDemandTemp is Wolf.HeatDemandTemp;

  /** flue gas temperature (info value i31) */
  @Ebus.example(
    "panel 42, read after the burner stopped",
    "50 22 09 45 01",
    "b8 01"
  )
  model FlueGasTemp is Wolf.FlueGasTemp;

  /** outside temperature (info value i33) */
  @Ebus.example("panel 10", "50 22 74 0c 00", "64 00")
  model OutsideTemp is Wolf.OutsideTemp;

  /** domestic hot water temperature (info value i34) */
  @Ebus.example("panel 54", "50 22 cc 0e 00", "1c 02")
  model DHWTemp is Wolf.DHWTemp;

  /** pump, 0 off and 1 on (register 466): the boiler's only pump, on in heating and while hot water is loaded (through the diverter valve), off without demand */
  @ext(0x81, 0xd2, 0x01)
  @Ebus.example("the boiler pump, on", "50 22 81 d2 01", "01 00")
  model PumpStatus is CrcRead<UIN>;

  /** error status, 0 when no error is pending */
  @ext(0x5c, 0x01, 0x00)
  @Ebus.example("no fault pending", "50 22 5c 01 00", "00 00")
  model ErrorStatus is CrcRead<UIN>;

  /** maximum flow temperature (parameter P31) */
  @ext(0xf4, 0x27, 0x00)
  @Ebus.example("panel 75", "50 22 f4 27 00", "ee 02")
  model SupplyMaxTemp is CrcRead<temp10>;

  // --- Info values in XRAM (50 00, area 3), read only ---
  // Block 0xe316 to 0xe31c of the vendor tool's oil table WH04370 (04.xx), which the tool's oil
  // form reads for these info values. Its XRAM page is 0xe0, so an address in page 0xe3 is sent
  // with the page item 06 0xe3 in front of the area item, never with area 0. The tested 05.20
  // automat answered with the layout of that table: each byte with a reference matched the panel
  // or the register read at the same moment (the return temperature one degree above ReturnTemp).

  /** info values i30, i31, i36, i37, i19 and i16, XRAM 0xe316 to 0xe31c */
  @inherit(memr)
  @ext(0x4e, 0x06, 0xe3, 0x63, 0x16)
  @Ebus.example(
    "firstbyte 0, supplytemp 50, fluegastemp 28, returntemp 27, combustionairtemp 25, waterpressure 1.9, combustionchamberpressure 0.2",
    "50 00 4e 06 e3 63 16",
    "00 32 1c 1b 19 d8 13 02"
  )
  model SensorValues {
    /** flow temperature (info value i30) */
    SupplyTemp: oilTemp;

    /** flue gas temperature (info value i31) */
    FlueGasTemp: oilTemp;

    /** return temperature (info value i36) */
    ReturnTemp: oilTemp;

    /** combustion air temperature (info value i37) */
    CombustionAirTemp: oilTemp;

    // XRAM 0xe31a: the vendor table names it after a water-pocket temperature sensor; it read
    // 0xd8 (-40 as a signed byte) on the tested boiler, possibly what an absent sensor reads.
    // Meaning not established.
    ign1: IGN;

    /** system pressure (info value i19); moves by 0.1 to 0.2 bar with the pump on or off, so a step of that size is no leak */
    // Named water pressure, not system pressure: stock ebusd discovery for Home Assistant
    // matches "temp" anywhere in message plus field name, and "systempressure" contains it.
    @unit("bar")
    @divisor(10)
    WaterPressure: UCH;

    /** combustion-chamber pressure (info value i16) */
    @unit("mbar")
    @divisor(10)
    CombustionChamberPressure: UCH;
  }

  // XRAM 0xe245 of WH04370, page 0xe2. The vendor table gives the byte signed and the form two
  // items for it (100 minus the byte, and the byte); on the tested 05.20 automat the panel's i22
  // showed the byte itself.
  /** heating pump rating set value (info value i22), XRAM 0xe245: 0 with the pump off, the rating of parameter P44 just after the pump started with the burner off */
  @inherit(memr)
  @ext(0xe5, 0x06, 0xe2, 0x03, 0x45)
  @Ebus.example("17:04 local, pump off", "50 00 e5 06 e2 03 45", "00 00")
  @Ebus.example(
    "17:06 local, pump just started, burner off",
    "50 00 e5 06 e2 03 45",
    "00 23"
  )
  model PumpLoad {
    value: percent0;
  }

  // --- Status broadcast (50 0A to 0xfe from 0xf1), passive ---
  // Conditional on purpose: the condition holds wherever this file is loaded (it is selected by
  // that scan answer), and a conditional message is not refused by ebusd next to another
  // conditional one with the same key. ka/Status of the broadcast file has this key, and takes
  // the telegram while a system manager (Kromschroeder at 15) answers the scan; without the
  // condition ebusd would refuse this message where it loads the file of 15 first, and stop
  // reading this file at it. Evidence: status-broadcast-owner.
  // The telegram KaStatus of the broadcast file decodes, with the meaning of the bytes on this
  // boiler. ebusd takes a passive message with a fixed source before one without, and this file
  // is loaded for hardware 5103 only: on the WTC-OB this message gets the telegram, elsewhere
  // KaStatus keeps it (and stays empty on the WTC-OB). The source 0xf1 and the bits are those of
  // one boiler without system manager. Byte 6 read 0xff in every telegram, although that boiler
  // has a flue gas sensor; bits not named here were never seen set in 13 days.
  /** status the oil boiler broadcasts every 30 s */
  @passive
  @zz(BROADCAST)
  @qq(0xf1)
  @ext(0x50, 0x0a)
  @conditionExt(Id.Id.mf, 0x08, "80")
  @Ebus.example(
    "burner off, H1 released, diverter on the radiators",
    "50 0a 01 00 00 42 00 54 ff 6c 00 09 b3 07 33"
  )
  @Ebus.example(
    "oil boiler WTC-OB, reported as burner running: phase 3 and no flame bit, time not given",
    "50 0a 01 03 00 42 63 48 ff 6c 00 09 b3 07 33"
  )
  model Status {
    /** status byte */
    Status1: UCH;

    /** operating phase (info value i10) */
    @values(Wolf._oilOperatingPhase)
    OperatingPhase: UCH;

    Ukn2_1: BI0;
    Ukn2_2: BI1;
    Ukn2_3: BI2;
    @values(Wolf._onoff) Flame: BI3;
    @values(Wolf._onoff) SolenoidValve1: BI4;
    @values(Wolf._onoff) SolenoidValve2: BI5;
    Ukn2_7: BI6;

    /** set during the cutoff of a warning W12 (phase 12), seen once */
    @values(Wolf._onoff)
    Cutoff: BI7;

    Ukn3_1: BI0;

    /** heating release from input H1 */
    @values(Wolf._onoff)
    HeatingRelease: BI1;

    Ukn3_3: BI2;
    Ukn3_4: BI3;
    Ukn3_5: BI4;
    Ukn3_6: BI5;
    @values(Wolf._onoff) DiverterHeating: BI6;
    @values(Wolf._onoff) DiverterDHW: BI7;

    /** burner load */
    Load: percent0;

    /** boiler flow temperature */
    SupplyTemp: temp1;

    // Byte 6, typed as on the other boilers' status (boiler-status-byte6); 0xff on this boiler.
    /** storage tank temperature; which sensor it is (buffer B10 or B11 on a WTC-A) is not established; not available without one */
    StorageTemp: temp1;

    /** domestic hot water temperature */
    DHWTemp: temp1;

    /** outside temperature */
    OutsideTemp: temp2;

    /** outside temperature, weighted over time */
    OutsideWeightedTemp: temp2;

    /** boiler flow setpoint */
    SupplySetTemp: temp0;
  }

  // --- Heating-specialist parameters read as registers (50 22), read only ---
  // The register numbers are those of the vendor tool's oil form; each value matched the panel.

  /** flue gas safety temperature (parameter P33) */
  @ext(0xf4, 0x03, 0x10)
  @Ebus.example("value 120.0", "50 22 f4 03 10", "b0 04")
  model FlueGasSafetyTemp is CrcRead<temp10>;

  /** burner rating of stage 1 (parameter P36) */
  @ext(0x78, 0x33, 0x10)
  @Ebus.example("value 25.5", "50 22 78 33 10", "ff 00")
  model BurnerLoadStage1 is CrcRead<power10>;

  /** burner rating of stage 2 (parameter P37) */
  @ext(0xb0, 0x34, 0x10)
  model BurnerLoadStage2 is CrcRead<power10>;

  // Named water pressure for the same reason as the field of SensorValues.
  /** minimum system pressure for a warning (parameter P39) */
  @ext(0x68, 0x33, 0x00)
  @Ebus.example("value 1.0", "50 22 68 33 00", "0a 00")
  model WaterPressureMin is CrcRead<pressure10>;

  /** post-purge time (parameter P62) */
  @ext(0x2c, 0x48, 0x0c)
  @Ebus.example("value 30", "50 22 2c 48 0c", "1e 00")
  model PostPurgeTime is CrcRead<seconds>;

  /** ignition point threshold (parameter P63) */
  @ext(0x04, 0x2d, 0x10)
  @Ebus.example("value 70", "50 22 04 2d 10", "46 00")
  model IgnitionThreshold is CrcRead<UIN>;

  /** fan speed of stage 2 (parameter P77): 3500 + 20 x this value, in 1/min */
  @ext(0x08, 0x36, 0x10)
  @Ebus.example("value 176", "50 22 08 36 10", "b0 00")
  model FanSpeedStage2 is CrcRead<UIN>;

  /** fan speed of stage 1 (parameter P78): 2700 + 20 x this value, in 1/min */
  @ext(0x54, 0x37, 0x10)
  model FanSpeedStage1 is CrcRead<UIN>;

  // --- Heating-specialist parameters in EEPROM (50 00, area 2), read only ---
  // The parameter block of the vendor tool's oil table WH04370, EEPROM 0x43 to 0x6c, read in the
  // four 12-byte reads the reporter made (0x3a to 0x69). A byte is a field when the tool names it
  // as a parameter; every value read matched the panel except where a comment says otherwise.

  /** heating-specialist parameter P11, EEPROM 0x3a to 0x45 */
  @inherit(memr)
  @ext(0xfe, 0xb2, 0x3a)
  @Ebus.example(
    "firstbyte 0, fluegasdamper 0",
    "50 00 fe b2 3a",
    "00 00 00 ff 00 ff 00 00 00 00 00 00 00"
  )
  model InstallerParameters1 {
    @maxLength(11)
    ign1: IGN;

    /** flue-gas damper option, 0 or 1 (parameter P11) */
    FlueGasDamper: UCH;
  }

  /** heating-specialist parameters P10, P13 to P19, P40 and P71, EEPROM 0x46 to 0x51 */
  @inherit(memr)
  @ext(0x82, 0xb2, 0x46)
  model InstallerParameters2 {
    /** pump continuous run, 0 or 1 (parameter P40) */
    PumpContinuous: UCH;

    /** eBUS supply option, 0 or 1 (parameter P71) */
    EbusSupply: UCH;

    /** hot-water pump after the hydraulic separator, 0 or 1 (parameter P19) */
    DHWPumpAfterSeparator: UCH;

    @maxLength(1)
    ign1: IGN;

    /** configuration, the device type (parameter P10) */
    Configuration: UCH;

    // EEPROM 0x4b, the boiler address P12 in the vendor tool, read 0 where the panel showed 1:
    // not defined until a second reading settles how it is stored.
    @maxLength(1)
    ign2: IGN;

    /** function of the multi-function output MFA1 (parameter P13) */
    FunctionMFA1: UCH;

    /** function of the multi-function output MFA2 (parameter P14) */
    FunctionMFA2: UCH;

    /** function of the output VA1 (parameter P15) */
    FunctionVA1: UCH;

    /** function of the input H1 (parameter P16) */
    FunctionH1: UCH;

    /** function of the input H2 (parameter P17) */
    FunctionH2: UCH;

    /** special level in heating operation (parameter P18) */
    SpecialLevelTemp: temp0;
  }

  /** heating-specialist parameters P20 to P23, P30 to P32, P34, P38, P41, P46 and P49, EEPROM 0x52 to 0x5d */
  @inherit(memr)
  @ext(0x96, 0xb2, 0x52)
  model InstallerParameters3 {
    /** outside sensor correction (parameter P20) */
    @unit("K")
    OutsideTempCorrection: SCH;

    /** building type, 0 or 1 (parameter P21) */
    BuildingType: UCH;

    /** steepness of the heating curve (parameter P22) */
    @divisor(2)
    GradientCurve: UCH;

    /** system frost protection temperature (parameter P23) */
    FrostProtectionTemp: temp0s;

    /** minimum flow temperature (parameter P30) */
    SupplyMinTemp: temp0;

    /** maximum flow temperature (parameter P31) */
    SupplyMaxTemp: temp0;

    /** flow switching difference (parameter P32) */
    @unit("K")
    SupplySwitchDiff: UCH;

    /** mode of the variable-speed pump (parameter P46) */
    PumpControlMode: UCH;

    /** inertia of the pump control (parameter P49) */
    @unit("s")
    PumpControlInertia: UCH;

    /** burner short-cycle lock (parameter P34): 0 where the panel shows --- */
    @unit("min")
    BurnerBlockingTime: UCH;

    /** burner stage mode (parameter P38) */
    BurnerStageMode: UCH;

    /** pump run-on time after heating operation (parameter P41) */
    @unit("min")
    PumpRunOnHeating: UCH;
  }

  /** heating-specialist parameters P42 to P45, P47, P48, P50 to P54 and P70, EEPROM 0x5e to 0x69 */
  @inherit(memr)
  @ext(0x9a, 0xb2, 0x5e)
  model InstallerParameters4 {
    /** heating pump rating with the burner on, stage 1 (parameter P42) */
    PumpLoadStage1: percent0;

    /** heating pump rating with the burner on, stage 2 (parameter P43) */
    PumpLoadStage2: percent0;

    /** control difference at the hydraulic separator (parameter P47) */
    @unit("K")
    SeparatorControlDiff: UCH;

    /** flow to return temperature difference of the pump control (parameter P48) */
    @unit("K")
    FlowReturnDiffTemp: UCH;

    /** hot-water pump rating (parameter P45) */
    PumpLoadDHW: percent0;

    /** heating pump rating with the burner off (parameter P44) */
    PumpLoadBurnerOff: percent0;

    /** flow temperature excess while the hot water is loaded (parameter P50) */
    @unit("K")
    DHWBoostTemp: SCH;

    /** hot-water switching difference (parameter P51): the panel shows it negative, 5 is -5 K */
    @unit("K")
    DHWSwitchDiff: UCH;

    /** maximum hot-water load time (parameter P52) */
    @unit("min")
    DHWLoadTimeMax: UCH;

    /** hot-water reduction in setback (parameter P53): the panel shows it negative, 15 is -15 K */
    @unit("K")
    DHWSetbackReduction: UCH;

    /** circulation pump run-on time (parameter P54) */
    @unit("min")
    CirculationPumpRunOn: UCH;

    /** service interval, in burner hours (parameter P70) */
    @unit("h")
    @factor(100)
    ServiceInterval: UCH;
  }

  // --- Operating statistics, fault counters and fault history (50 00, EEPROM), read only ---
  // Addresses of the vendor tool's oil table WH04370, confirmed on the tested 05.20 automat for
  // the reads below: each counter with a panel value matched it, and history entry 5 matched
  // the panel's fault memory byte for byte. A WTC-OB 18-B with software 05.10 gave the same
  // layout: its service counter, oil consumption, burner hours and burner starts matched the
  // panel's i40 to i47. Code 0x06 sets the high byte of the address.

  /** operating statistics, EEPROM 0x33e to 0x349: failed ignitions, flame losses, service counter, oil consumption, burner hours */
  @inherit(memr)
  @ext(0x52, 0x06, 0x03, 0xb2, 0x3e)
  @Ebus.example(
    "firstbyte 0, failedignitions 0, flamelosses 0, servicecounter 340, oilconsumption 998, burnerhours 340",
    "50 00 52 06 03 b2 3e",
    "00 00 00 00 00 54 01 e6 03 00 54 01 00"
  )
  model OperatingStatistics1 {
    /** number of failed ignitions */
    FailedIgnitions: UIN;

    // EEA_N_FLAUSFALL; info value i48 by its meaning, the one reading (0 against 0) does not
    // tell it from the counter of warning W22.
    /** number of flame losses, by the firmware symbol */
    FlameLosses: UIN;

    // EEA_H_WART_BON: read 340 with the burner hours at 340, where the panel showed i45 = 34
    // (the manual gives i45 in h x 10); no service since the installation of that boiler. A
    // second WTC-OB (05.20) read 903 against 3661 burner hours: a counter of its own. A third
    // (05.10) read 9504 against 15251 burner hours, with i45 = 950 on its panel.
    /** time since the last service (info value i45 shows it in tens of hours) */
    @unit("h")
    ServiceCounter: UIN;

    // Read 19993 where the panel showed i46 = 19 (thousands) and i47 = 993 (05.10).
    /** oil consumption (info values i46 and i47) */
    @unit("l")
    OilConsumption: U3N;

    /** burner hours (info values i42 and i43) */
    @unit("h")
    BurnerHours: U3N;
  }

  /** operating statistics, EEPROM 0x34a to 0x351: burner starts, hours with mains on, mains switch-ons */
  @inherit(memr)
  @ext(0xae, 0x06, 0x03, 0x72, 0x4a)
  model OperatingStatistics2 {
    /** burner starts (info values i40 and i41) */
    BurnerStarts: U3N;

    /** hours with mains on */
    @unit("h")
    OperatingHours: U3N;

    /** number of mains switch-ons */
    PowerOnCount: UIN;
  }

  // The oil automat keeps one counter per warning and one per fault of the same number; only
  // those of number 12 were read. The others (EEPROM 0x352 to 0x3c9) are hypotheses, below.
  /** counters of fault F12 and warning W12, flow temperature above its limit, EEPROM 0x354 to 0x357 */
  @inherit(memr)
  @ext(0xc8, 0x06, 0x03, 0x32, 0x54)
  @Ebus.example(
    "firstbyte 0, fault 0, warning 34",
    "50 00 c8 06 03 32 54",
    "00 00 00 22 00"
  )
  model FaultCounters12 {
    /** number of faults F12 */
    Fault: UIN;

    /** number of warnings W12 */
    Warning: UIN;
  }

  // 16 entries of 16 bytes at EEPROM 0x1bc to 0x2bb, entry n at 0x1bc + 16 x (n - 1), each read
  // in two parts (bytes 0 to 3 and 4 to 15, the split that was read for entry 5 across 0x200).
  // The entries are numbered in memory order, not by age: FaultHistoryEntry1 is the first slot
  // (0x1bc), not the panel's "fault 1". The most recent is the entry the pointer names (entry 5
  // was the panel's fault 1 when the pointer read 5).
  /** fault history: number (1 to 16) of the most recent entry, EEPROM 0x2bc; the entries are numbered in memory order, so entry 1 is not the most recent */
  @inherit(memr)
  @ext(0x10, 0x06, 0x02, 0x02, 0xbc)
  @Ebus.example("firstbyte 0, value 5", "50 00 10 06 02 02 bc", "00 05")
  model FaultHistoryPointer {
    value: UCH;
  }

  /** fault history entry 1, in memory order: fault, operating phase, load and burner run time */
  @ext(0x04, 0x06, 0x01, 0x32, 0xbc)
  model FaultHistoryEntry1 is Wolf.OilFaultHistoryEntry;

  /** fault history entry 1, in memory order: pressure, valves, temperatures and burner starts */
  @ext(0x88, 0x06, 0x01, 0xb2, 0xc0)
  model FaultHistoryEntry1Values is Wolf.OilFaultHistoryValues;

  /** fault history entry 2, in memory order: fault, operating phase, load and burner run time */
  @ext(0x74, 0x06, 0x01, 0x32, 0xcc)
  model FaultHistoryEntry2 is Wolf.OilFaultHistoryEntry;

  /** fault history entry 2, in memory order: pressure, valves, temperatures and burner starts */
  @ext(0x98, 0x06, 0x01, 0xb2, 0xd0)
  model FaultHistoryEntry2Values is Wolf.OilFaultHistoryValues;

  /** fault history entry 3, in memory order: fault, operating phase, load and burner run time */
  @ext(0x64, 0x06, 0x01, 0x32, 0xdc)
  model FaultHistoryEntry3 is Wolf.OilFaultHistoryEntry;

  /** fault history entry 3, in memory order: pressure, valves, temperatures and burner starts */
  @ext(0xa8, 0x06, 0x01, 0xb2, 0xe0)
  model FaultHistoryEntry3Values is Wolf.OilFaultHistoryValues;

  /** fault history entry 4, in memory order: fault, operating phase, load and burner run time */
  @ext(0x54, 0x06, 0x01, 0x32, 0xec)
  model FaultHistoryEntry4 is Wolf.OilFaultHistoryEntry;

  /** fault history entry 4, in memory order: pressure, valves, temperatures and burner starts */
  @ext(0xb8, 0x06, 0x01, 0xb2, 0xf0)
  model FaultHistoryEntry4Values is Wolf.OilFaultHistoryValues;

  /** fault history entry 5, in memory order: fault, operating phase, load and burner run time */
  @ext(0x44, 0x06, 0x01, 0x32, 0xfc)
  @Ebus.example(
    "firstbyte 0, number 12, kind warning, operatingphase ControlRelease, load 25.5, burnerruntime 93",
    "50 00 44 06 01 32 fc",
    "00 0c 07 33 5d"
  )
  model FaultHistoryEntry5 is Wolf.OilFaultHistoryEntry;

  /** fault history entry 5, in memory order: pressure, valves, temperatures and burner starts */
  @ext(0xd0, 0x06, 0x02, 0xb2, 0x00)
  @Ebus.example(
    "firstbyte 0, combustionchamberpressure 0.6, divertervalve 1, solenoidvalves 1, supplytemp 94, fluegastemp 64, outsidetemp 15, dhwtemp 63, combustionairtemp 29, startssincelastfault 1",
    "50 00 d0 06 02 b2 00",
    "00 06 01 01 5e 40 0f 3f 1d 01 00 00 00"
  )
  model FaultHistoryEntry5Values is Wolf.OilFaultHistoryValues;

  /** fault history entry 6, in memory order: fault, operating phase, load and burner run time */
  @ext(0x2c, 0x06, 0x02, 0x32, 0x0c)
  model FaultHistoryEntry6 is Wolf.OilFaultHistoryEntry;

  /** fault history entry 6, in memory order: pressure, valves, temperatures and burner starts */
  @ext(0xc0, 0x06, 0x02, 0xb2, 0x10)
  model FaultHistoryEntry6Values is Wolf.OilFaultHistoryValues;

  /** fault history entry 7, in memory order: fault, operating phase, load and burner run time */
  @ext(0x3c, 0x06, 0x02, 0x32, 0x1c)
  model FaultHistoryEntry7 is Wolf.OilFaultHistoryEntry;

  /** fault history entry 7, in memory order: pressure, valves, temperatures and burner starts */
  @ext(0xf0, 0x06, 0x02, 0xb2, 0x20)
  model FaultHistoryEntry7Values is Wolf.OilFaultHistoryValues;

  /** fault history entry 8, in memory order: fault, operating phase, load and burner run time */
  @ext(0x0c, 0x06, 0x02, 0x32, 0x2c)
  model FaultHistoryEntry8 is Wolf.OilFaultHistoryEntry;

  /** fault history entry 8, in memory order: pressure, valves, temperatures and burner starts */
  @ext(0xe0, 0x06, 0x02, 0xb2, 0x30)
  model FaultHistoryEntry8Values is Wolf.OilFaultHistoryValues;

  /** fault history entry 9, in memory order: fault, operating phase, load and burner run time */
  @ext(0x1c, 0x06, 0x02, 0x32, 0x3c)
  model FaultHistoryEntry9 is Wolf.OilFaultHistoryEntry;

  /** fault history entry 9, in memory order: pressure, valves, temperatures and burner starts */
  @ext(0x90, 0x06, 0x02, 0xb2, 0x40)
  model FaultHistoryEntry9Values is Wolf.OilFaultHistoryValues;

  /** fault history entry 10, in memory order: fault, operating phase, load and burner run time */
  @ext(0x6c, 0x06, 0x02, 0x32, 0x4c)
  model FaultHistoryEntry10 is Wolf.OilFaultHistoryEntry;

  /** fault history entry 10, in memory order: pressure, valves, temperatures and burner starts */
  @ext(0x80, 0x06, 0x02, 0xb2, 0x50)
  model FaultHistoryEntry10Values is Wolf.OilFaultHistoryValues;

  /** fault history entry 11, in memory order: fault, operating phase, load and burner run time */
  @ext(0x7c, 0x06, 0x02, 0x32, 0x5c)
  model FaultHistoryEntry11 is Wolf.OilFaultHistoryEntry;

  /** fault history entry 11, in memory order: pressure, valves, temperatures and burner starts */
  @ext(0xb0, 0x06, 0x02, 0xb2, 0x60)
  model FaultHistoryEntry11Values is Wolf.OilFaultHistoryValues;

  /** fault history entry 12, in memory order: fault, operating phase, load and burner run time */
  @ext(0x4c, 0x06, 0x02, 0x32, 0x6c)
  model FaultHistoryEntry12 is Wolf.OilFaultHistoryEntry;

  /** fault history entry 12, in memory order: pressure, valves, temperatures and burner starts */
  @ext(0xa0, 0x06, 0x02, 0xb2, 0x70)
  model FaultHistoryEntry12Values is Wolf.OilFaultHistoryValues;

  /** fault history entry 13, in memory order: fault, operating phase, load and burner run time */
  @ext(0x5c, 0x06, 0x02, 0x32, 0x7c)
  model FaultHistoryEntry13 is Wolf.OilFaultHistoryEntry;

  /** fault history entry 13, in memory order: pressure, valves, temperatures and burner starts */
  @ext(0x50, 0x06, 0x02, 0xb2, 0x80)
  model FaultHistoryEntry13Values is Wolf.OilFaultHistoryValues;

  /** fault history entry 14, in memory order: fault, operating phase, load and burner run time */
  @ext(0xac, 0x06, 0x02, 0x32, 0x8c)
  model FaultHistoryEntry14 is Wolf.OilFaultHistoryEntry;

  /** fault history entry 14, in memory order: pressure, valves, temperatures and burner starts */
  @ext(0x40, 0x06, 0x02, 0xb2, 0x90)
  model FaultHistoryEntry14Values is Wolf.OilFaultHistoryValues;

  /** fault history entry 15, in memory order: fault, operating phase, load and burner run time */
  @ext(0xbc, 0x06, 0x02, 0x32, 0x9c)
  model FaultHistoryEntry15 is Wolf.OilFaultHistoryEntry;

  /** fault history entry 15, in memory order: pressure, valves, temperatures and burner starts */
  @ext(0x70, 0x06, 0x02, 0xb2, 0xa0)
  model FaultHistoryEntry15Values is Wolf.OilFaultHistoryValues;

  /** fault history entry 16, in memory order: fault, operating phase, load and burner run time */
  @ext(0x8c, 0x06, 0x02, 0x32, 0xac)
  model FaultHistoryEntry16 is Wolf.OilFaultHistoryEntry;

  /** fault history entry 16, in memory order: pressure, valves, temperatures and burner starts */
  @ext(0x60, 0x06, 0x02, 0xb2, 0xb0)
  model FaultHistoryEntry16Values is Wolf.OilFaultHistoryValues;

  // --- Manufacturer-level parameters (A group of the vendor tool's oil form), read only ---
  // Register numbers of the oil form; every one answered on the tested boiler. Their meaning and
  // scaling are not in the tool's code and no panel value was compared: raw values.

  /** manufacturer parameter A17 of the vendor tool, raw value, meaning not established */
  @ext(0x8c, 0x43, 0x10)
  model ParameterA17 is CrcRead<UIN>;

  /** manufacturer parameter A23 of the vendor tool, raw value, meaning not established */
  @ext(0x44, 0x44, 0x10)
  model ParameterA23 is CrcRead<UIN>;

  /** manufacturer parameter A24 of the vendor tool, raw value, meaning not established */
  @ext(0x18, 0x45, 0x10)
  model ParameterA24 is CrcRead<UIN>;

  /** manufacturer parameter A25 of the vendor tool, raw value, meaning not established */
  @ext(0xfc, 0x46, 0x10)
  model ParameterA25 is CrcRead<UIN>;

  /** manufacturer parameter A26 of the vendor tool, raw value, meaning not established */
  @ext(0x32, 0x6c, 0x02)
  model ParameterA26 is CrcRead<UIN>;

  /** manufacturer parameter A27 of the vendor tool, raw value, meaning not established */
  @ext(0xa0, 0x47, 0x10)
  model ParameterA27 is CrcRead<UIN>;

  /** manufacturer parameter A28 of the vendor tool, raw value, meaning not established */
  @ext(0x5a, 0x08, 0x02)
  model ParameterA28 is CrcRead<UIN>;

  /** manufacturer parameter A32 of the vendor tool, raw value, meaning not established */
  @ext(0x30, 0x48, 0x10)
  model ParameterA32 is CrcRead<UIN>;

  /** manufacturer parameter A35 of the vendor tool, raw value, meaning not established */
  @ext(0x6c, 0x49, 0x10)
  model ParameterA35 is CrcRead<UIN>;

  /** manufacturer parameter A36 of the vendor tool, raw value, meaning not established */
  @ext(0x88, 0x4a, 0x10)
  model ParameterA36 is CrcRead<UIN>;

  /** manufacturer parameter A37 of the vendor tool, raw value, meaning not established */
  @ext(0xd4, 0x4b, 0x10)
  model ParameterA37 is CrcRead<UIN>;

  /** manufacturer parameter A38 of the vendor tool, raw value, meaning not established */
  @ext(0x1c, 0x4c, 0x10)
  model ParameterA38 is CrcRead<UIN>;

  /** manufacturer parameter A39 of the vendor tool, raw value, meaning not established */
  @ext(0x40, 0x4d, 0x10)
  model ParameterA39 is CrcRead<UIN>;

  /** manufacturer parameter A41 of the vendor tool, raw value, meaning not established */
  @ext(0xa4, 0x4e, 0x10)
  model ParameterA41 is CrcRead<UIN>;

  /** manufacturer parameter A43 of the vendor tool, raw value, meaning not established */
  @ext(0xf8, 0x4f, 0x10)
  model ParameterA43 is CrcRead<UIN>;

  // --- Operating statistics as registers (50 22), read only, at the user level "service" ---
  // A second path to counters that OperatingStatistics1 and OperatingStatistics2 above read from
  // EEPROM: the registers the panel's info values i40 to i47 show, each matched against the panel
  // of a WTC-OB 18-B with software 05.10 (evidence wtc-ob-18b-owner-reads). Every line carries the
  // ebusd user level "service", so that only a client granted it sees these messages; the EEPROM
  // reads stay the public path. A counter is two registers, the remainder below 1000 and the
  // thousands; ebusd reads each as a message of its own and cannot add them: the counter is the
  // sum of the two values (the thousands are scaled by 1000 here). Whether the automat answers
  // both registers of a pair in one telegram is not on record.

  /** burner starts, the part below 1000 (info value i41); with BurnerStartsThousands, OperatingStatistics2 BurnerStarts */
  @auth("service")
  @ext(0x8c, 0x7c, 0x0c)
  @Ebus.example("panel i41 117", "50 22 8c 7c 0c", "75 00")
  model BurnerStartsRemainder is CrcRead<UIN>;

  /** burner starts, the thousands (info value i40); with BurnerStartsRemainder, OperatingStatistics2 BurnerStarts */
  @auth("service")
  @ext(0xd0, 0x7d, 0x0c)
  @inherit(crcr)
  @Ebus.example("panel i40 104", "50 22 d0 7d 0c", "68 00")
  model BurnerStartsThousands {
    @factor(1000)
    value: UIN;
  }

  /** burner hours, the part below 1000 (info value i43); with BurnerHoursThousands, OperatingStatistics1 BurnerHours */
  @auth("service")
  @ext(0x34, 0x7e, 0x0c)
  @Ebus.example("panel i43 251", "50 22 34 7e 0c", "fb 00")
  model BurnerHoursRemainder is CrcRead<hours>;

  /** burner hours, the thousands (info value i42); with BurnerHoursRemainder, OperatingStatistics1 BurnerHours */
  @auth("service")
  @ext(0x68, 0x7f, 0x0c)
  @inherit(crcr)
  @Ebus.example("panel i42 15", "50 22 68 7f 0c", "0f 00")
  model BurnerHoursThousands {
    @factor(1000)
    value: hours;
  }

  /** oil consumption, the thousands (info value i46); with OilConsumptionRemainder, OperatingStatistics1 OilConsumption */
  @auth("service")
  @ext(0x36, 0xd0, 0x0e)
  @inherit(crcr)
  @Ebus.example("panel i46 19", "50 22 36 d0 0e", "13 00")
  model OilConsumptionThousands {
    @unit("l")
    @factor(1000)
    value: UIN;
  }

  /** oil consumption, the part below 1000 (info value i47); with OilConsumptionThousands, OperatingStatistics1 OilConsumption */
  @auth("service")
  @ext(0x6a, 0xd1, 0x0e)
  @inherit(crcr)
  @Ebus.example("panel i47 993", "50 22 6a d1 0e", "e1 03")
  model OilConsumptionRemainder {
    @unit("l")
    value: UIN;
  }

  // The register of BurnerServiceHours of the gas automats, in tens of hours: 950 where
  // ServiceCounter of OperatingStatistics1 read 9504 h.
  /** time since the last service (info value i45), in steps of 10 h; OperatingStatistics1 ServiceCounter to the hour */
  @auth("service")
  @ext(0x0a, 0xbc, 0x02)
  @inherit(crcr)
  @Ebus.example("panel i45 950", "50 22 0a bc 02", "b6 03")
  model BurnerServiceHours {
    @factor(10)
    value: hours;
  }

  // --- Live values as registers (50 22), read only, at the user level "service" ---
  // Second paths to values the Status broadcast and SupplyTemp above carry, each matched against
  // the panel of the same WTC-OB 18-B (evidence wtc-ob-18b-owner-reads). Status is a broadcast
  // ebusd receives and cannot ask for: these registers are the one path a client can poll for
  // the phase and the flame. Where a system manager answers the scan, the broadcast fills
  // ka/Status and Status here stays empty; the registers are read from the automat all the same.

  // Register 0x0175: answered 0, 3, 5, 7 across a burner start as the panel's i10 stepped.
  /** operating phase (info value i10); Status OperatingPhase */
  @auth("service")
  @ext(0x85, 0x75, 0x01)
  @inherit(crcr)
  @Ebus.example("panel i10 7", "50 22 85 75 01", "07 00")
  model OperatingPhaseRegister {
    @values(Wolf._oilOperatingPhase)
    value: UIN;
  }

  // Register 0x0051: 0 before the start, 1 from the safety time (phase 4) on, as the panel's
  // i32 (manual 83314005 p. 46: flame signal, 0 no flame, 1 flame).
  /** flame signal (info value i32); Status Flame */
  @auth("service")
  @ext(0x94, 0x51, 0x00)
  @inherit(crcr)
  @Ebus.example("panel i32 1", "50 22 94 51 00", "01 00")
  model FlameSignal {
    @values(Wolf._onoff)
    value: UIN;
  }

  // Register 0x0c1d: the same answer bytes as SupplyTemp (register 0x000d) seconds apart, and
  // the same rise after a burner start, both to the degree of the panel's i30.
  /** flow temperature (info value i30) by register 0x0c1d; SupplyTemp */
  @auth("service")
  @ext(0x94, 0x1d, 0x0c)
  @Ebus.example("panel i30 33", "50 22 94 1d 0c", "4a 01")
  model SupplyTempRegister is CrcRead<otemp10>;

  // --- The same counters, both registers of a pair in one grouped read (50 22), read only, at the
  // user level "service" ---
  // The grouped form of the service the automat answers above: a check byte over the register
  // addresses, then the addresses, answered with their values in request order. Read on a WTC-OB
  // 18-B (software 05.10): each pair answered the bytes of the two single reads made just before
  // it (evidence wtc-ob-18b-owner-reads). Both halves of a counter come from the same moment, so
  // the sum is right even while the thousands step.

  /** burner starts in one read of registers 0x0c7c and 0x0c7d, the counter being the sum of the two fields; OperatingStatistics2 BurnerStarts */
  @auth("service")
  @ext(0x0c, 0x7c, 0x0c, 0x7d, 0x0c)
  @inherit(crcr)
  @Ebus.example("starts 104159", "50 22 0c 7c 0c 7d 0c", "9f 00 68 00")
  model BurnerStartsPair {
    /** part below 1000 (info value i41) */
    Remainder: UIN;

    /** thousands (info value i40) */
    @factor(1000)
    Thousands: UIN;
  }

  /** burner hours in one read of registers 0x0c7e and 0x0c7f, the counter being the sum of the two fields; OperatingStatistics1 BurnerHours */
  @auth("service")
  @ext(0xa4, 0x7e, 0x0c, 0x7f, 0x0c)
  @inherit(crcr)
  @Ebus.example("hours 15266", "50 22 a4 7e 0c 7f 0c", "0a 01 0f 00")
  model BurnerHoursPair {
    /** part below 1000 (info value i43) */
    Remainder: hours;

    /** thousands (info value i42) */
    @factor(1000)
    Thousands: hours;
  }

  /** oil consumption in one read of registers 0x0ed0 and 0x0ed1, the counter being the sum of the two fields; OperatingStatistics1 OilConsumption */
  @auth("service")
  @ext(0x82, 0xd0, 0x0e, 0xd1, 0x0e)
  @inherit(crcr)
  @Ebus.example("oil 20011 l", "50 22 82 d0 0e d1 0e", "14 00 0b 00")
  model OilConsumptionPair {
    /** thousands (info value i46) */
    @unit("l")
    @factor(1000)
    Thousands: UIN;

    /** part below 1000 (info value i47) */
    @unit("l")
    Remainder: UIN;
  }

  /** fault and warning counters, F11, EEPROM 0x352 to 0x353; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultCounterGroup1 is Wolf.HcObFaultCounterGroup1;

  /** fault and warning counters, F13, W14, F15, W15, F16, EEPROM 0x358 to 0x361; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultCounterGroup2 is Wolf.HcObFaultCounterGroup2;

  /** fault and warning counters, W16, F17, W17, F19, W19, EEPROM 0x362 to 0x36b; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultCounterGroup3 is Wolf.HcObFaultCounterGroup3;

  /** fault and warning counters, W43, F21, W21, F22, W22, EEPROM 0x36c to 0x375; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultCounterGroup4 is Wolf.HcObFaultCounterGroup4;

  /** fault and warning counters, F23, W24, W25, W27, W28, EEPROM 0x376 to 0x37f; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultCounterGroup5 is Wolf.HcObFaultCounterGroup5;

  /** fault and warning counters, F29, F30, F31, F32, W33, EEPROM 0x380 to 0x389; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultCounterGroup6 is Wolf.HcObFaultCounterGroup6;

  /** fault and warning counters, W34, W35, F36, W36, F37, EEPROM 0x38a to 0x393; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultCounterGroup7 is Wolf.HcObFaultCounterGroup7;

  /** fault and warning counters, F38, F39, F41, W42, F43, EEPROM 0x394 to 0x39d; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultCounterGroup8 is Wolf.HcObFaultCounterGroup8;

  /** fault and warning counters, F44, F45, F47, F48, F50, EEPROM 0x39e to 0x3a7; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultCounterGroup9 is Wolf.HcObFaultCounterGroup9;

  /** fault and warning counters, F51, F52, F53, F54, F55, EEPROM 0x3a8 to 0x3b1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultCounterGroup10 is Wolf.HcObFaultCounterGroup10;

  /** fault and warning counters, F56, F57, F58, EEPROM 0x3b2 to 0x3b7; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultCounterGroup11 is Wolf.HcObFaultCounterGroup11;

  /** fault and warning counters, F70, F71, EEPROM 0x3c6 to 0x3c9; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultCounterGroup12 is Wolf.HcObFaultCounterGroup12;

  /** shut-offs, warm and cold starts of the oil automat, EEPROM 0x336 to 0x33d; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model StartStatistics is Wolf.HcObStartStatistics;

  /** end-user settings of the boiler automat, EEPROM 0xc3 to 0xca; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model UserSettings is Wolf.HcObUserSettings;

  /** system parameters A4 to A40 of the boiler automat, EEPROM 0xa1 to 0xaa; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model InstallerParametersA is Wolf.HcObInstallerParametersA;

  /** inputs of the boiler automat, XRAM 0xe1fe; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatInputs is Wolf.HcObAutomatInputs;

  /** burner inputs and outputs of the boiler automat, XRAM 0xe31d and 0xe31e; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatOutputs is Wolf.HcObAutomatOutputs;

  /** pump and relay outputs of the boiler automat, XRAM 0xe246; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatPumpOutputs is Wolf.HcObAutomatPumpOutputs;

  /** actual fan speed of the boiler automat, XRAM 0xe312 and 0xe313; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatFanSpeed is Wolf.HcObAutomatFanSpeed;

  /** flow setpoint in force of the boiler automat, XRAM 0xe462 and 0xe463; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatSupplySetpoint is Wolf.HcObAutomatSupplySetpoint;
}
