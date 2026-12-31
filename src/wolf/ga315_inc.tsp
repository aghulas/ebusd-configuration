import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";
import "./hypotheses_inc.tsp";
import "./bits_inc.tsp";

using Ebus;
using Ebus.Num;
using Ebus.Str;

namespace Wolf;

// Reads addressed to a gas boiler automat of the WTC-A series that answers the scan with
// identification W, software 0315 and hardware 0301 (ZZ from the file name), seen on
// WTC 15-A and WTC 25-A boilers. SW0315 in the file name makes ebusd load this file for that
// software only, in place of the controller file 08..hc, which is not meant for this boiler.
// Established on one WTC 25-A, a single boiler without system manager, the status broadcast of a
// second one, and the settings of a third one beside its panel (third-party data). Read only. Evidence: second-installation-ebus2mqtt,
// automat-firmware-tables, wtc25a-sw0315-third-party-reads, wtc25a-sw0315-live-values,
// vendor-tool-wtc-a-settings-coding-2026-12-24.
// Written once for every boiler address: 08 and, in a cascade, the addresses of boilers B to E. A
// circuit file lists this part; what depends on the bus address (status broadcast, heat demand) is there.
namespace Ga315_inc {
  // --- Heating-specialist parameters in EEPROM (50 00, area 2), read only ---
  // The vendor tool's table for this software starts the block at 0x17 and ends it with a check
  // byte at 0x3c, computed as on the WTC-GB; a dump of one WTC 25-A from 0x00 confirms that byte.
  // Compared with that boiler's display: P20, P30, P31, P36, P37, P41, P42 and P43. Two more WTC 25-A, beside their
  // panels or recorded settings, add P11, P13 to P15, P17, P21 to P23, P32 to P35, P38 to P40, P45, P50 to P53, P70 and
  // P72. Not compared: P18, P44, P71, A7, A8, A9, A12, A13. The place and the coding are those of the vendor tool: on a
  // simulated 03.15 automat with the dump of that WTC 25-A, and with two more sets of bytes, it showed each as predicted. They stand
  // after the fields a message had before, so that those keep their position; what lies in front
  // of them is read by InstallerParameters15 and 16. The requests df b2 1b, e3 b2 27 and f7 b2 33
  // were seen answered by that boiler, all the requests of this block by a third one.
  // P31 at 0x17, the first byte of the block. It equalled the display (44 °C) on that boiler,
  // where a room-led control moves P31 several times a day, so it may change between reads.
  // This four-byte request was not sent by the reporter, whose dump does not say how it was read.

  /** heating-specialist parameters P11, P31, P32, P34 and P71, EEPROM 0x17 to 0x1a */
  @inherit(memr)
  @ext(0x23, 0x32, 0x17)
  model InstallerParameters0 {
    /** maximum flow temperature (parameter P31) */
    SupplyMaxTemp: temp0;

    /** flow switching difference (parameter P32) */
    @unit("K")
    SupplySwitchDiff: UCH;

    /** burner short-cycle lock (parameter P34) */
    @unit("min")
    BurnerBlockingTime: BI0_4;

    /** gas type (parameter P11) */
    @values(_gasType)
    GasType: BI4_2;

    /** eBUS supply (parameter P71) */
    @values(_onoff)
    EbusSupply: BI6;

    @maxLength(1)
    ign1: IGN;
  }

  // Twelve bytes from 0x1b, the request and answer of the same WTC 25-A. The table places P36,
  // A11, P37, P40/P21/P41, P42, P43, P45/P51, P50, P38, P39 and the cascade address in these
  // bytes, and every byte read decodes inside the range of its parameter; only P42 and P43 were
  // compared with the display (60 and 70 %), and P43 followed a change made on the boiler. P40, P21
  // and P41 are read by InstallerParameters4, P36 and P37 by InstallerParameters5; A11 and the
  // cascade address are left out.

  /** heating-specialist parameters P38, P39, P42, P43, P45, P50 and P51, EEPROM 0x1b to 0x26 */
  @inherit(memr)
  @ext(0xdf, 0xb2, 0x1b)
  @Ebus.example(
    "P42 60 % and P43 70 %, as on the display",
    "50 00 df b2 1b",
    "00 82 51 51 99 83 3c 46 60 14 ff 04 00"
  )
  model InstallerParameters {
    @maxLength(5)
    ign1: IGN;

    /** minimum pump rating (parameter P42) */
    PumpLoadMin: percent0;

    /** maximum pump rating (parameter P43) */
    PumpLoadMax: percent0;

    /** hot-water switching difference (parameter P51), as the panel shows it */
    @values(_dhwSwitchDiffGa)
    @unit("K")
    DHWSwitchDiff: BI0_3;

    /** hot-water pump rating (parameter P45) */
    @factor(5)
    @unit("%")
    PumpLoadDHW: BI3_5;

    /** flow temperature excess while the hot water is loaded (parameter P50) */
    @unit("K")
    DHWBoostTemp: UCH;

    /** maximum rating in hot-water operation (parameter P38) */
    @values(_ratingPercent)
    @unit("%")
    LoadMaxDHW: U1L;

    /** O2 correction (parameter P39) */
    @divisor(10)
    @unit("%")
    O2Correction: SCH;

    @maxLength(1)
    ign2: IGN;
  }

  // P41 in the low six bits of 0x1f, in a message of its own so that InstallerParameters keeps
  // its fields. It equalled the display (3 min) on the same WTC 25-A; bits 6 and 7 are P21 and P40.
  // This one-byte request was seen answered by a third WTC 25-A.

  /** heating-specialist parameters P21, P40 and P41, EEPROM 0x1f */
  @inherit(memr)
  @ext(0xa7, 0x02, 0x1f)
  model InstallerParameters4 {
    /** pump run-on time after heating operation (parameter P41) */
    @unit("min")
    PumpRunOnHeating: BI0_6;

    /** building type, 0 or 1 (parameter P21) */
    BuildingType: BI6;

    /** continuous run of the pump in heating operation (parameter P40) */
    @values(_onoff)
    PumpContinuous: BI7;
  }

  // P36 at 0x1c and P37 at 0x1e, in a message of its own so that InstallerParameters keeps its
  // fields. Both equalled the display on the same WTC 25-A (0x51 = 32 %, 0x99 = 60 %, the
  // gateway showing 60 too). The table's scale, 0.390625 per step plus 0.39, has no integer
  // divisor in ebusd: the value list _ratingPercent, shared with 08.w.ga12, names each raw value,
  // by its whole percent where the panel sets it (percent x 2.55 rounded down: 81 = 32, 153 = 60).
  // 0x1d (A11 by the table) is left out. This three-byte request was seen answered by a third
  // WTC 25-A.

  /** heating-specialist parameters P36 and P37, EEPROM 0x1c to 0x1e */
  @inherit(memr)
  @ext(0x98, 0x22, 0x1c)
  model InstallerParameters5 {
    /** minimum boiler rating (parameter P36) */
    @values(_ratingPercent)
    @unit("%")
    LoadMin: U1L;

    @maxLength(1)
    ign1: IGN;

    /** maximum rating in heating operation (parameter P37) */
    @values(_ratingPercent)
    @unit("%")
    LoadMaxHeating: U1L;
  }

  // The next twelve bytes from 0x27 and from 0x33, the requests and answers of the same WTC 25-A.
  // The vendor tool's table predicted P20 at 0x2e and P30 at 0x37; both bytes equalled the
  // display and the slot reads below (-1 K and 41 °C). Each field reads the same parameter as
  // the slot read of the same name.

  /** heating-specialist parameters P15, P17, P20, P23, P35 and A13, EEPROM 0x27 to 0x32 */
  @inherit(memr)
  @ext(0xe3, 0xb2, 0x27)
  model InstallerParameters2 {
    @maxLength(7)
    ign1: IGN;

    /** outside sensor correction (parameter P20) */
    OutsideTempCorrection: temp0sk;

    @maxLength(1)
    ign2: IGN;

    /** start gas quantity at ignition (parameter P35) */
    @divisor(2)
    @unit("%")
    GasStartAmount: UCH;

    /** function of the input H2 (parameter P17) */
    @values(_inputH2FunctionGa)
    FunctionH2: BI0_3;

    /** frost protection of the installation (parameter P23) */
    @values(_frostProtectionGa)
    @unit("°C")
    FrostProtectionTemp: BI3_5;

    /** function of the input H1 (parameter P15) */
    @values(_inputH1FunctionGa)
    FunctionH1: BI0_3;

    /** maximum spread between the sensors eSTB and NTC (parameter A13) */
    @values(_sensorSpreadGa)
    @unit("K")
    SensorSpreadMax: BI3_5;
  }

  /** heating-specialist parameters P13, P14, P30, P72, A7, A9 and A12, EEPROM 0x33 to 0x3e */
  @inherit(memr)
  @ext(0xf7, 0xb2, 0x33)
  model InstallerParameters3 {
    @maxLength(4)
    ign1: IGN;

    /** minimum flow temperature (parameter P30) */
    SupplyMinTemp: temp0;

    /** maximum spread between flow and flue gas temperature (parameter A7) */
    @unit("K")
    FlowFlueGasSpreadMax: UCH;

    /** maximum rise of the flow temperature (parameter A9) */
    @values(_supplyGradientGa)
    @unit("K/s")
    SupplyGradientMax: U1L;

    /** manufacturer parameter A12 of the vendor tool, 0 or 1, meaning not established */
    ParameterA12: BI2;

    /** O2 correction, lower range (parameter P72) */
    @values(_o2CorrectionLowGa)
    @unit("%")
    O2CorrectionLow: BI4_4;

    /** function of the output MFA (parameter P13) */
    @values(_outputFunctionGa)
    FunctionMFA: BI0_4;

    /** function of the output VA (parameter P14) */
    @values(_outputFunctionGa)
    FunctionVA: BI4_4;

    @maxLength(3)
    ign2: IGN;
  }

  // The settings in front of P20 and P30. The two requests are the vendor tool's own to this
  // software; a third WTC 25-A answered both, with the bytes its other answers hold.
  // P44: on a combi boiler (P60 to P62) the byte 0x2a has another use, not established here. How the
  // "off" of the manual is stored is not known. A12: the tool names it by two abbreviations only.

  /** heating-specialist parameters P44, P52 and P53, EEPROM 0x20 to 0x2b */
  @inherit(memr)
  @ext(0xe4, 0xb2, 0x20)
  model InstallerParameters15 {
    @maxLength(7)
    ign1: IGN;

    /** maximum hot-water load time (parameter P52) */
    @unit("min")
    DHWLoadTimeMax: UCH;

    @maxLength(2)
    ign2: IGN;

    /** control difference at the hydraulic separator (parameter P44) */
    @unit("K")
    SeparatorControlDiff: BI0_4;

    /** hot-water reduction in setback (parameter P53): the panel shows it negative, 15 is -15 K */
    @values(_storageSetbackGa)
    @unit("K")
    DHWSetbackReduction: UCH;
  }

  /** heating-specialist parameters P18, P22, P33, P70 and A8, EEPROM 0x2c to 0x37 */
  @inherit(memr)
  @ext(0xe8, 0xb2, 0x2c)
  model InstallerParameters16 {
    @maxLength(1)
    ign1: IGN;

    /** steepness of the heating curve (parameter P22) */
    @divisor(2)
    GradientCurve: UCH;

    @maxLength(5)
    ign2: IGN;

    /** special level in heating operation (parameter P18) */
    SpecialLevelTemp: temp0;

    /** service interval, in burner hours (parameter P70) */
    @values(_serviceIntervalGa)
    @unit("h")
    ServiceInterval: UCH;

    /** flue gas temperature at which the burner is switched off (parameter P33) */
    FlueGasSafetyTemp: temp0;

    /** boiler rating at ignition (parameter A8) */
    @values(_ratingPercent)
    @unit("%")
    IgnitionLoad: U1L;

    @maxLength(1)
    ign3: IGN;
  }

  // --- Heating-specialist parameters read through the display slots (50 03), read only ---
  // The request is one data byte, the slot. Each value equalled the boiler display on two
  // WTC 25-A. InstallerParameters2 and InstallerParameters3 above read the same two parameters
  // from EEPROM.

  /** minimum flow temperature (parameter P30) */
  @inherit(slotr)
  @ext(0x1e)
  @Ebus.example("P30 41 °C, as on the display", "50 03 1e", "36 29 17 1f 08 08")
  @Ebus.example("P30 8 °C, as on the panel", "50 03 1e", "36 08 17 1f 08 08")
  model SupplyMinTemp {
    @maxLength(1)
    ign1: IGN;

    value: temp0;

    @maxLength(4)
    ign2: IGN;
  }

  /** outside sensor correction (parameter P20) */
  @inherit(slotr)
  @ext(0x14)
  @Ebus.example("P20 -1 K, as on the display", "50 03 14", "37 ff 11 15 fc fc")
  @Ebus.example("P20 0 K, as on the panel", "50 03 14", "37 00 11 15 fc fc")
  model OutsideTempCorrection {
    @maxLength(1)
    ign1: IGN;

    value: temp0sk;

    @maxLength(4)
    ign2: IGN;
  }

  // --- Live values and counters, read only ---
  // Read on one WTC 25-A at 08 with its panel beside it, burner off and in operation, by its owner. The
  // flow, hot-water and outside temperatures of the same series are in Ga315_sensors_inc below.
  // Evidence: wtc25a-sw0315-live-values.

  // 58 and 38 °C, as I31 of the panel.
  /** flue gas temperature of the boiler automat, RAM 0x60 */
  @inherit(memr)
  @ext(0x3c, 0x01, 0x60)
  @Ebus.example("panel I31 58 °C, burner off", "50 00 3c 01 60", "00 3a")
  @Ebus.example(
    "panel I31 38 °C, burner in operation",
    "50 00 3c 01 60",
    "00 26"
  )
  model AutomatFlueGasTemp {
    /** flue gas temperature */
    FlueGasTemp: temp0s;
  }

  // 3 and 61, as I32 of the panel.
  /** ionisation signal of the boiler automat, RAM 0x61 */
  @inherit(memr)
  @ext(0x3d, 0x01, 0x61)
  @Ebus.example("panel I32 3, burner off", "50 00 3d 01 61", "00 03")
  @Ebus.example("panel I32 61, burner in operation", "50 00 3d 01 61", "00 3d")
  model AutomatIonisation {
    /** ionisation signal, raw */
    Ionisation: UCH;
  }

  // 1440 and 0 1/min: I23 of the panel shows a tenth, 144 and 0. The byte before it, RAM 0x70, goes with
  // the fan (1470 beside 1440, 0 at shutdown while the fan still turned). The vendor tool shows it as the
  // set speed; the panel shows none, so it is left out here.
  /** actual fan speed of the boiler automat, RAM 0x71 */
  @inherit(memr)
  @ext(0x9c, 0x11, 0x70)
  @Ebus.example("panel I23 0, burner off", "50 00 9c 11 70", "00 00 00")
  @Ebus.example(
    "panel I23 144, burner in operation",
    "50 00 9c 11 70",
    "00 31 30"
  )
  model AutomatFanSpeed {
    ign1: IGN;

    /** actual fan speed */
    @unit("1/min")
    @factor(30)
    FanSpeedActual: UCH;
  }

  // Burner starts and hours as I42 and I43 of the panel, which show them divided by 1024 and by 100;
  // the operating hours have no panel value: they stepped by one, and stand at the same place on
  // 03.06. One of 25 answers began with 05 and held three right bytes, then five wrong ones, which decode
  // to plausible counters. Hence the range of the first byte: ebusd refuses such an answer as a whole
  // (except ff, see firstByteZero).
  /** operating hours, burner hours and burner starts of the boiler automat, EEPROM 0xeb to 0xf2 */
  @inherit(memrBare)
  @ext(0xa7, 0x72, 0xeb)
  @Ebus.example(
    "panel I42 548, I43 365",
    "50 00 a7 72 eb",
    "00 fa 77 02 c3 8e 21 91 08"
  )
  model TotalCounters {
    /** first answer byte: 0; an answer with another value is not valid */
    FirstByte: firstByteZero;

    /** hours with the mains on (vendor symbol EEA_H_PON) */
    @unit("h")
    OperatingHours: U3N;

    /** burner hours (vendor symbol EEA_H_BON) */
    @unit("h")
    BurnerHours: UIN;

    /** burner starts (vendor symbol EEA_N_ZUE) */
    BurnerStarts: U3N;
  }

  // The vendor's symbols call these two bytes burner hours and ignitions of the day; they read 166 h. Worked out
  // from the panel of two days before and TotalCounters they are I41 and I40, and the vendor's tool shows them so. One byte each: 255 is a value (U1L), as for I41 on 03.06. The automat keeps the starts in steps of
  // 4, so the panel can show up to 3 more. The two bytes behind them are mains switch-ons by the vendor's symbol, compared
  // with nothing: left out. Evidence: wtc25a-sw0315-counters-since-reset.
  /** burner hours and starts since reset (info values I41 and I40), EEPROM 0xe0 and 0xe1 */
  @inherit(memr)
  @ext(0xd4, 0x32, 0xe0)
  @Ebus.example("166 h, 336 starts", "50 00 d4 32 e0", "00 a6 54 2a 01")
  model Counters {
    /** burner operating hours since reset (info value I41) */
    @unit("h")
    BurnerHours: U1L;

    /** burner starts since reset, in steps of 4 (info value I40) */
    @factor(4)
    BurnerStarts: U1L;

    @maxLength(2)
    ign1: IGN;
  }

  // Lowest and highest signal the pump gets in heating operation: P42 and P43. P42 set from 40 to 45 at the panel of a
  // WTC 25-A changed the first byte from 28 to 2d; 70 is P43 as InstallerParameters reads it. Evidence: wtc25a-sw0315-pump-and-load.
  /** range of the pump signal of the boiler automat, RAM 0x89 and 0x8a */
  @inherit(memr)
  @ext(0x65, 0x11, 0x89)
  @Ebus.example("P42 40 %, P43 70 %", "50 00 65 11 89", "00 28 46")
  @Ebus.example("P42 set to 45 % at the panel", "50 00 65 11 89", "00 2d 46")
  model AutomatPumpSignalRange {
    /** lowest pump signal */
    @unit("%")
    Lowest: SCH;

    /** highest pump signal */
    @unit("%")
    Highest: UCH;
  }

  // The signal sent to the pump, not a measured speed: P42 with the burner off, P43 with the burner on, 60 (P45)
  // once, 0 once, 9 s before the pump bit of AutomatOutputs was read set.
  /** signal of the heating pump of the boiler automat, RAM 0xb3 */
  @inherit(memr)
  @ext(0xef, 0x01, 0xb3)
  @Ebus.example("P42 40 %, burner off", "50 00 ef 01 b3", "00 28")
  @Ebus.example("P42 45 %, burner off", "50 00 ef 01 b3", "00 2d")
  @Ebus.example("P43 70 %, burner on", "50 00 ef 01 b3", "00 46")
  model AutomatPumpSignal {
    /** signal of the heating pump */
    @unit("%")
    Value: UCH;
  }

  // One hot-water charge and 22 heating runs of a WTC 25-A, four hours of raw telegrams. Evidence: wtc25a-sw0315-hot-water-cycle-2026-12-27.
  // Only the hot-water bit is decoded. On from the read after the tank fell through 45 °C (setpoint 50, P51 5 K) to the last one before
  // it passed 50 °C; the status broadcast still said hot water for three more minutes, the run-on of the pump. The vendor tool names bit 04
  // winter operation and bit 08 chimney sweep: 04 went off for a minute with the heating release, 08 was never on, so neither is decoded.
  /** demand bits of the boiler automat, RAM 0x21 */
  @inherit(memr)
  @ext(0x7d, 0x01, 0x21)
  @Ebus.example("tank below its setpoint, burner on", "50 00 7d 01 21", "00 f6")
  @Ebus.example("tank at its setpoint, pump run-on", "50 00 7d 01 21", "00 f4")
  model AutomatDemandBits {
    /** hot-water demand */
    @values(_onoff)
    DHWDemand: BI1;
  }

  // On in every read while the status broadcast said hot water, run-on of the pump included, and in no other. The automat drives the
  // valve, or on a boiler with P13 = 4 a charging pump at the output MFA; nothing here reports where the valve stands.
  /** changeover valve of the boiler automat, RAM 0x28: the command, not the position */
  @inherit(memr)
  @ext(0x74, 0x01, 0x28)
  @Ebus.example("hot-water charge, burner on", "50 00 74 01 28", "00 5c")
  @Ebus.example("heating, burner on", "50 00 74 01 28", "00 14")
  model AutomatChangeoverValve {
    /** hot-water command of the changeover valve (vendor symbol PUWWANF) */
    @values(_onoff)
    ChangeoverValveDHW: BI3;
  }

  // Seconds, high byte first. 300 through each of 22 heating runs, with P34 at 5 min, then down by one a second from the moment the flame
  // went out; no heating run began before 0. It stayed 0 through the hot-water charge and after it. The default page of the
  // request is XRAM 0xff.
  /** burner cycle lock of the boiler automat, XRAM 0xff08 and 0xff09: P34 while the burner heats, then the time left; 0 for hot water */
  @inherit(memr)
  @ext(0x5c, 0x13, 0x08)
  @Ebus.example("heating run, P34 5 min", "50 00 5c 13 08", "00 01 2c")
  @Ebus.example("29 s after the burner stopped", "50 00 5c 13 08", "00 01 0f")
  @Ebus.example("lock over, or hot-water charge", "50 00 5c 13 08", "00 00 00")
  model AutomatCycleLock {
    /** burner cycle lock */
    @unit("min")
    @divisor(60)
    Value: UIR;
  }

  // --- Memory reads whose meaning comes from the vendor service tool alone. The automat answers
  // 50 00 in the established reads of this file, and a WTC 25-A (03.15) has answered every request below, with no panel value that
  // settles one. AutomatOutputs is open in part: the pump and the gas valves follow the status, MFA the hot-water charge; the two
  // valves were only seen together, VA never on. The records of the workbench give the bytes.
  // Hypotheses at the user level NOT_YET_CONFIRMED, records of the workbench ---

  /** standby flag of the boiler automat, RAM 0x20; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatStandby is Wolf.HcGa315AutomatStandby;

  /** release bits of the boiler automat, RAM 0x22; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatReleaseBits is Wolf.HcGa315AutomatReleaseBits;

  /** inputs of the boiler automat, RAM 0x27; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatInputs is Wolf.HcGa315AutomatInputs;

  /** outputs of the boiler automat, RAM 0x2b; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatOutputs is Wolf.HcGa315AutomatOutputs;

  /** ignition output of the boiler automat, RAM 0x2c; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatIgnition is Wolf.HcGa315AutomatIgnition;

  /** byte of the boiler automat at RAM 0x5b that the vendor tool shows as hydraulic separator sensor B11, raw; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatSeparatorByte is Wolf.HcGa315AutomatSeparatorByte;

  /** flow temperature B12 of the boiler automat, RAM 0x64; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatSupplyTempB12 is Wolf.HcGa315AutomatSupplyTempB12;

  /** buffer temperature of the boiler automat, RAM 0x66; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatBufferTemp is Wolf.HcGa315AutomatBufferTemp;

  /** gas signal of the boiler automat, RAM 0x62 and 0x63; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatGasSignal is Wolf.HcGaAutomatGasSignal;

  /** current fault code of the boiler automat, RAM 0x65; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatFaultCode is Wolf.HcAutomatFaultCode;

  /** flow and hot-water setpoints of the boiler automat, RAM 0x6e and 0x6f; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatSetpoints is Wolf.HcGaAutomatSetpoints;

  /** fan PWM signal of the boiler automat, RAM 0x77; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatFanPWM is Wolf.HcGaAutomatFanPWM;

  /** fault counters 1 of the boiler automat, codes 66 to 61, EEPROM 0xa2 to 0xab; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultCounters1 is Wolf.HcGaFaultCounters1;

  /** fault counters 2 of the boiler automat, codes 53 to 43, EEPROM 0xac to 0xb5; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultCounters2 is Wolf.HcGaFaultCounters2;

  /** fault counters 3 of the boiler automat, codes 42 to 36, EEPROM 0xb6 to 0xbf; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultCounters3 is Wolf.HcGaFaultCounters3;

  /** fault counters 4 of the boiler automat, codes 35 to 30, EEPROM 0xc0 to 0xc9; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultCounters4 is Wolf.HcGaFaultCounters4;

  /** fault counters 5 of the boiler automat, codes 24 to 18, EEPROM 0xca to 0xd3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultCounters5 is Wolf.HcGaFaultCounters5;

  /** fault counters 6 of the boiler automat, codes 16 to 12, EEPROM 0xd4 to 0xdd; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultCounters6 is Wolf.HcGaFaultCounters6;

  /** fault counter 7 of the boiler automat, code 11, EEPROM 0xde to 0xdf; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultCounters7 is Wolf.HcGaFaultCounters7;

  /** burner hours counted by the boiler automat since the last service, EEPROM 0x9c to 0x9d; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatServiceHours is Wolf.HcGaAutomatServiceHours;

  /** place of the newest entry of the fault history of the boiler automat, EEPROM 0x13c; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultHistoryPointer is Wolf.HcGaFaultHistoryPointer;

  /** fault history, entry 1, in memory order of the boiler automat, EEPROM 0x100 to 0x109; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultHistoryEntry1 is Wolf.HcGaFaultHistoryEntry1;

  /** fault history, entry 2, in memory order of the boiler automat, EEPROM 0x10a to 0x113; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultHistoryEntry2 is Wolf.HcGaFaultHistoryEntry2;

  /** fault history, entry 3, in memory order of the boiler automat, EEPROM 0x114 to 0x11d; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultHistoryEntry3 is Wolf.HcGaFaultHistoryEntry3;

  /** fault history, entry 4, in memory order of the boiler automat, EEPROM 0x11e to 0x127; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultHistoryEntry4 is Wolf.HcGaFaultHistoryEntry4;

  /** fault history, entry 5, in memory order of the boiler automat, EEPROM 0x128 to 0x131; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultHistoryEntry5 is Wolf.HcGaFaultHistoryEntry5;

  /** fault history, entry 6, in memory order of the boiler automat, EEPROM 0x132 to 0x13b; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultHistoryEntry6 is Wolf.HcGaFaultHistoryEntry6;

  /** manufacturer settings (S codes, 1/2) of the boiler automat, EEPROM 0x01 to 0x0a; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model ManufacturerSettings1 is Wolf.HcGaManufacturerSettings1;

  /** manufacturer settings (S codes, 2/2) of the boiler automat, EEPROM 0x0b to 0x14; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model ManufacturerSettings2 is Wolf.HcGaManufacturerSettings2;

  /** ionisation setpoint in force, raw of the boiler automat, RAM 0xc4; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatIonisationSetpoint is Wolf.HcGa315AutomatIonisationSetpoint;
}

// Three temperatures and the burner load the status broadcast carries too, for the boilers of a cascade: the broadcast is the
// manager's there, and these reads are the one source. At 08 they are second paths to Status, in
// 08.w.ga315.SW0315. No automat of this software was read at another address.
namespace Ga315_sensors_inc {
  /** outside temperature of the boiler automat, RAM 0x5f */
  @inherit(memr)
  @ext(0x03, 0x01, 0x5f)
  model AutomatOutsideTemp {
    /** outside temperature, sensor B1 */
    OutsideTemp: temp0s;
  }

  /** flow temperature of the boiler automat, RAM 0x68 */
  @inherit(memr)
  @ext(0x34, 0x01, 0x68)
  model AutomatSupplyTemp {
    /** flow temperature of the eSTB sensor */
    SupplyTemp: temp0s;
  }

  /** burner load of the boiler automat, XRAM 0xff07 */
  @inherit(memr)
  @ext(0xe3, 0x03, 0x07)
  model AutomatLoad {
    /** burner load */
    @unit("%")
    Load: UCH;
  }

  /** hot-water temperature of the boiler automat, RAM 0x6a */
  @inherit(memr)
  @ext(0x36, 0x01, 0x6a)
  model AutomatDHWTemp {
    /** hot-water temperature */
    DHWTemp: temp0s;
  }
}

// The end-user settings of boilers B to E, as a hypothesis: no automat of this software has been read at another address
// than 08, and the coding of the vendor tool does not confirm an address. At 08 the message is public, in 08.w.ga315.SW0315.
namespace Ga315_user_inc {
  /** end-user settings of the boiler automat, EEPROM 0x3d to 0x43; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model UserSettings is Wolf.GaUserSettings;
}
