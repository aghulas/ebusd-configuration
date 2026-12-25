import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";
import "./hypotheses_inc.tsp";
import "./bits_inc.tsp";

using Ebus;
using Ebus.Num;
using Ebus.Str;

namespace Wolf;

// Reads addressed to a gas boiler automat of the WTC-A series (WTC 15-A to 45-A) that answers
// the scan with identification W and software 1200 (ZZ 0x08 from the file name). SW1200 in the
// file name makes ebusd load this file for that software only, in place of the controller file
// 08..hc, which is not meant for this boiler. Established on one WTC 45-A, a single boiler
// without system manager (third-party data: a passive capture and three memory dumps around
// changes made on the panel). Read only. Evidence: wtc45a-third-party-data.
namespace ga12 {
  // --- Status broadcast (50 0A to 0xfe from 0xf1), passive ---
  // Conditional on purpose: the condition holds wherever this file is loaded (it is selected by
  // that scan answer), and a conditional message is not refused by ebusd next to another
  // conditional one with the same key. ka/Status of the broadcast file has this key, and takes
  // the telegram while a system manager (Kromschroeder at 15) answers the scan; without the
  // condition ebusd would refuse this message where it loads the file of 15 first, and stop
  // reading this file at it. Evidence: status-broadcast-owner.
  // The telegram KaStatus of the broadcast file decodes, with the meaning of the bytes on this
  // boiler. ebusd takes a passive message with a fixed source before one without, and this file
  // is loaded for software 1200 only: there this message gets the telegram, elsewhere KaStatus
  // keeps it. On the WTC 45-A the storage tank and hot-water bytes read 0xff in every telegram
  // (no tank sensor at the boiler).
  /** status the gas boiler broadcasts every 30 s */
  @passive
  @zz(BROADCAST)
  @qq(0xf1)
  @ext(0x50, 0x0a)
  @conditionExt(Id.Id.mf, 0x08, "80")
  @Ebus.example(
    "gas WTC 45-A, single boiler: burner on minimum load, no flue gas sensor, no tank",
    "50 0a 01 06 7f 42 1a 4c ff ff 00 09 de 0a 1f"
  )
  @Ebus.example(
    "burner off, the pump in continuous run",
    "50 0a 01 00 47 02 1d 48 ff ff 00 09 de 0a 1f"
  )
  model Status is Wolf.GasAStatus;

  // --- Heating-specialist parameters in EEPROM (50 00, area 2), read only ---
  // The parameter block of the automat runs from EEPROM 0x17 to 0x3b, with its check byte at
  // 0x3c (the rule of the WTC-GB block). A byte is a field when it changed with one parameter
  // changed on the panel of the WTC 45-A, by one step, between two memory dumps. The ID reads
  // the ten bytes 0x17 to 0x20; its check byte is that of the Weishaupt routine, but a request
  // of this ID to software 1200 has not been seen (the dumps were read eight bytes at a time).
  // Left out: 0x19, which changed with P34 in its low four bits (5 to 15 min) under an
  // unchanged high nibble, a field ebusd types cannot carry; 0x1e, which changed from 0xff to
  // 0xfc with P37 from 100 to 99 %, a scale not settled by one step; the other bytes, which no
  // change moved.

  /** heating-specialist parameters P31, P32, P41 and P42, EEPROM 0x17 to 0x20 */
  @inherit(memr)
  @ext(0xef, 0x92, 0x17)
  model InstallerParameters {
    /** maximum flow temperature (parameter P31) */
    SupplyMaxTemp: temp0;

    /** flow switching difference (parameter P32) */
    @unit("K")
    SupplySwitchDiff: UCH;

    @maxLength(6)
    ign1: IGN;

    /** pump run-on time after heating operation (parameter P41) */
    @unit("min")
    PumpRunOnHeating: BI0_6;

    /** minimum pump rating (parameter P42) */
    PumpLoadMin: percent0;
  }

  // Twelve bytes from 0x19, placed by the vendor tool's table for this software (0012366), whose
  // byte for every parameter changed in the dumps is the byte that moved (P31, P32, P34, P37, P41,
  // P42) and whose check byte 0x3c is the one the dumps hold. Per field:
  // - P34 (low nibble of 0x19) changed with the panel in the dumps, 5 to 15 min.
  // - P11 (bits 4 and 5 of 0x19, the list index plus one) and P43 (0x21): offset from the vendor
  //   table only, not yet seen to change on a bus; one value each in the dumps (2, natural gas;
  //   90 %), not compared with the panel.
  // P36 (0x1c), P37 (0x1e) and P38 (0x24) are read by InstallerParameters3. The request shape
  // (code b2) is answered by automats 03.06 and 03.15; a request of this ID to software 1200 has
  // not been seen.

  /** heating-specialist parameters P34, P11 and P43, EEPROM 0x19 to 0x24 */
  @inherit(memr)
  @ext(0xdd, 0xb2, 0x19)
  model InstallerParameters2 {
    /** burner short-cycle lock (parameter P34) */
    @unit("min")
    BurnerBlockingTime: BI0_4;

    /** gas type (parameter P11) */
    @values(_gasType)
    GasType: BI4_2;

    @maxLength(7)
    ign1: IGN;

    /** maximum pump rating (parameter P43) */
    PumpLoadMax: percent0;

    @maxLength(3)
    ign2: IGN;
  }

  // Nine bytes from 0x1c, placed by the vendor tool's table for this software (0012366), with its
  // scale: the raw byte times 0.390625 plus 0.39, in %. ebusd has no integer divisor for that
  // scale, so the three fields take the value list _ratingPercent, which names the raw values the
  // panel sets by their whole percent (percent x 2.55 rounded down: 252 = 99, 255 = 100) and the
  // others by the vendor formula (253 = 99.2). U1L, since 0xff is a value here (100 %). Per field:
  // - P37 (0x1e) changed with the panel in the dumps, 0xff to 0xfc with 100 to 99 %.
  // - P36 (0x1c) and P38 (0x24): offset and scale from the vendor table only, not yet seen to
  //   change on a bus; one value each in the dumps, not compared with the panel.
  // The request (code 82, nine bytes of area 2) has not been seen answered by software 1200.

  /** heating-specialist parameters P36, P37 and P38, EEPROM 0x1c to 0x24 */
  @inherit(memr)
  @ext(0x54, 0x82, 0x1c)
  model InstallerParameters3 {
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

    @maxLength(5)
    ign2: IGN;

    /** maximum rating in hot-water operation (parameter P38) */
    @values(_ratingPercent)
    @unit("%")
    LoadMaxDHW: U1L;
  }

  // The other settings of the block, 0x19 to 0x3b. The coding of each is that of the vendor tool:
  // on a simulated 12.00 automat it showed the expected value for three sets of bytes, one of
  // them the block of the WTC 45-A. InstallerParameters8 to 10 are the tool's own requests to this
  // software; InstallerParameters11 reads one byte, a request never seen. None was seen answered
  // by a real automat: the bytes are known from the dumps (eight bytes at a time). Bytes left out
  // are read by the messages above, or are not settings of this list. Of these settings, A8 alone
  // was compared with the panel (73 %). Evidence: vendor-tool-wtc-a-settings-coding-2026-12-24,
  // wtc-a-stored-settings-map.
  // P44: on a combi boiler (P60 to P62) the byte 0x2a has another use, not established here. How
  // the "off" of the manual is stored is not known. A12: the tool names it by two abbreviations
  // only.

  /** heating-specialist parameters P21, P39, P40, P45, P50, P51 and P52, EEPROM 0x1c to 0x27 */
  @inherit(memr)
  @ext(0xd8, 0xb2, 0x1c)
  model InstallerParameters8 {
    @maxLength(3)
    ign1: IGN;

    /** building type, 0 or 1 (parameter P21) */
    BuildingType: BI6;

    /** continuous run of the pump in heating operation (parameter P40) */
    @values(_onoff)
    PumpContinuous: BI7;

    @maxLength(2)
    ign2: IGN;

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

    @maxLength(1)
    ign3: IGN;

    /** O2 correction (parameter P39) */
    @divisor(10)
    @unit("%")
    O2Correction: SCH;

    @maxLength(1)
    ign4: IGN;

    /** maximum hot-water load time (parameter P52) */
    @unit("min")
    DHWLoadTimeMax: UCH;
  }

  /** heating-specialist parameters P15, P17, P18, P20, P22, P23, P35, P44, P53 and A13, EEPROM 0x28 to 0x33 */
  @inherit(memr)
  @ext(0xec, 0xb2, 0x28)
  model InstallerParameters9 {
    @maxLength(2)
    ign1: IGN;

    /** control difference at the hydraulic separator (parameter P44) */
    @unit("K")
    SeparatorControlDiff: BI0_4;

    /** hot-water reduction in setback (parameter P53): the panel shows it negative, 15 is -15 K */
    @values(_storageSetbackGa)
    @unit("K")
    DHWSetbackReduction: UCH;

    @maxLength(1)
    ign2: IGN;

    /** steepness of the heating curve (parameter P22) */
    @divisor(2)
    GradientCurve: UCH;

    /** outside sensor correction (parameter P20) */
    OutsideTempCorrection: temp0sk;

    @maxLength(1)
    ign3: IGN;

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

    /** special level in heating operation (parameter P18) */
    SpecialLevelTemp: temp0;
  }

  /** heating-specialist parameters P13, P14, P30, P33, P70, P72, A7, A8, A9 and A12, EEPROM 0x34 to 0x3c */
  @inherit(memr)
  @ext(0x7c, 0x82, 0x34)
  model InstallerParameters10 {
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

    @maxLength(1)
    ign1: IGN;
  }

  /** heating-specialist parameter P71, EEPROM 0x19 */
  @inherit(memr)
  @ext(0xa1, 0x02, 0x19)
  model InstallerParameters11 {
    /** eBUS supply (parameter P71) */
    @values(_onoff)
    EbusSupply: BI6;
  }

  // --- RAM reads whose meaning comes from the vendor service tool's symbol file alone. One
  // owner of a WTC 15-A reports that they answer; no bytes are on record and no value was
  // compared with the panel. Hypotheses at the user level NOT_YET_CONFIRMED, records of the
  // workbench ---

  /** standby flag of the boiler automat, RAM 0x20; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatStandby is Wolf.HcGa12AutomatStandby;

  /** demand bits of the boiler automat, RAM 0x21; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatDemandBits is Wolf.HcGa12AutomatDemandBits;

  /** release bits of the boiler automat, RAM 0x22; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatReleaseBits is Wolf.HcGa12AutomatReleaseBits;

  /** inputs of the boiler automat, RAM 0x27; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatInputs is Wolf.HcGa12AutomatInputs;

  /** changeover valve of the boiler automat, RAM 0x28; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatChangeoverValve is Wolf.HcGa12AutomatChangeoverValve;

  /** outputs of the boiler automat, RAM 0x2b; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatOutputs is Wolf.HcGa12AutomatOutputs;

  /** ignition output of the boiler automat, RAM 0x2c; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatIgnition is Wolf.HcGa12AutomatIgnition;

  /** byte of the boiler automat at RAM 0x5b that the vendor tool shows as hydraulic separator sensor B11, raw; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatSeparatorByte is Wolf.HcGa12AutomatSeparatorByte;

  /** outside temperature of the boiler automat, RAM 0x5f; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatOutsideTemp is Wolf.HcGa12AutomatOutsideTemp;

  /** flue gas temperature of the boiler automat, RAM 0x60; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatFlueGasTemp is Wolf.HcGa12AutomatFlueGasTemp;

  /** buffer temperature of the boiler automat, RAM 0x66; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatBufferTemp is Wolf.HcGa12AutomatBufferTemp;

  /** flow temperature of the boiler automat, RAM 0x68; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatSupplyTemp is Wolf.HcGa12AutomatSupplyTemp;

  /** ionisation signal of the boiler automat, RAM 0x61; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatIonisation is Wolf.HcGaAutomatIonisation;

  /** current fault code of the boiler automat, RAM 0x65; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatFaultCode is Wolf.HcAutomatFaultCode;

  /** hot-water temperature of the boiler automat, RAM 0x6a; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatDHWTemp is Wolf.HcGaAutomatDHWTemp;

  /** flow and hot-water setpoints of the boiler automat, RAM 0x6e and 0x6f; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatSetpoints is Wolf.HcGaAutomatSetpoints;

  /** fan speed, set and actual of the boiler automat, RAM 0x70 and 0x71; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatFanSpeed is Wolf.HcGaAutomatFanSpeed;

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

  /** counters of the day and mains switch-ons of the boiler automat, EEPROM 0xe0 to 0xe3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatEventCounters is Wolf.HcGaAutomatEventCounters;

  /** operating hours, burner hours and burner starts of the boiler automat, EEPROM 0xeb to 0xf2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model TotalCounters is Wolf.HcGaTotalCounters;

  /** end-user settings of the boiler automat, EEPROM 0x3d to 0x43; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model UserSettings is Wolf.HcGaUserSettings;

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

  /** burner cycle lock of the boiler automat, XRAM 0xf05a and 0xf05b; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatCycleLock is Wolf.HcGa12AutomatCycleLock;

  /** ionisation setpoint in force, raw of the boiler automat, RAM 0xed; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatIonisationSetpoint is Wolf.HcGa12AutomatIonisationSetpoint;

  /** signal of the heating pump of the boiler automat, RAM 0xdc; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatPumpSignal is Wolf.HcGa12AutomatPumpSignal;
}
