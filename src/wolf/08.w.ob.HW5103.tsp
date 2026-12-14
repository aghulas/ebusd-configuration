import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";

using Ebus;
using Ebus.Num;
using Ebus.Str;

namespace Wolf;

// Register and memory reads addressed to an oil boiler automat WTC-OB (ZZ 0x08 from the file
// name). Established on one WTC-OB 35-B that answers the scan with identification W, software
// 0520 and hardware 5103, a single boiler without system manager. HW5103 in the file name makes
// ebusd load this file for that hardware only: the WTC-GB automats (hardware 0501) keep
// 08.w.bc1.SW1104, and an automat with another hardware keeps what it got before. The status
// this boiler broadcasts (50 0A to 0xfe) matches KaStatus of the broadcast file by its ID; no
// telegram of it was decoded with these definitions. Evidence: wtc-ob-third-party-reads, and
// oil-series-vendor-table for where the vendor tool reads each parameter.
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
  model SupplyTemp is Wolf.SupplyTemp;

  /** return temperature (info value i36) */
  model ReturnTemp is Wolf.ReturnTemp;

  // --- Heating-specialist parameters read as registers (50 22), read only ---
  // The register numbers are those of the vendor tool's oil form; each value matched the panel.

  /** flue gas safety temperature (parameter P33) */
  @ext(0xf4, 0x03, 0x10)
  model FlueGasSafetyTemp is CrcRead<temp10>;

  /** burner rating of stage 1 (parameter P36) */
  @ext(0x78, 0x33, 0x10)
  model BurnerLoadStage1 is CrcRead<power10>;

  /** burner rating of stage 2 (parameter P37) */
  @ext(0xb0, 0x34, 0x10)
  model BurnerLoadStage2 is CrcRead<power10>;

  /** minimum system pressure for a warning (parameter P39) */
  @ext(0x68, 0x33, 0x00)
  model SystemPressureMin is CrcRead<pressure10>;

  /** post-purge time (parameter P62) */
  @ext(0x2c, 0x48, 0x0c)
  model PostPurgeTime is CrcRead<seconds>;

  /** ignition point threshold (parameter P63) */
  @ext(0x04, 0x2d, 0x10)
  model IgnitionThreshold is CrcRead<UIN>;

  /** fan speed of stage 2 (parameter P77): 3500 + 20 x this value, in 1/min */
  @ext(0x08, 0x36, 0x10)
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
}
