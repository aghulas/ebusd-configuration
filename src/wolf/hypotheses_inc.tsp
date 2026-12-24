import "@ebusd/ebus-typespec";
import "../_templates.tsp";
import "./_templates.tsp";
import "./wtc_inc.tsp";
import "./bits_inc.tsp";

using Ebus;
using Ebus.Num;
using Ebus.Str;
using Ebus.Dtm;

namespace Wolf;

// Templates of read-only messages whose meaning is a hypothesis taken from the vendor service
// tool's forms, recorded in hypotheses/test-channel.toml of the workbench with the panel value
// that settles it. Each message made from them carries the user level NOT_YET_CONFIRMED (as the
// unconfirmed Vaillant definitions do), so that only a client granted that level sees it. A
// confirmed one moves to wtc_inc.tsp with an evidence record and loses the level; a refuted one
// is removed.

// Batch 2 (h006 to h025, those still open): registers the vendor tool asks for, read through ebusd on
// 2026-12-18 and 2026-12-19 (09 02) with an answer, whose meaning only the tool's forms give.

/** voltage in tenths of a volt */
@unit("V")
@divisor(10)
scalar volt10 extends UIN;

/** current in tenths of a milliampere */
@unit("mA")
@divisor(10)
scalar milliamp10 extends UIN;

enum _voltageOutputState {
  ManualOff: 0,
  ManualOn: 1,
  AutoOff: 2,
  AutoOn: 3,
}

/** state of a switched output, manual or automatic */
@values(_voltageOutputState)
scalar voltageOutputState extends UIN;

/** buffer temperature at the top (vendor form, register 118) */
@ext(0x60, 0x76, 0x00)
model HcBufferTopTemp is CrcRead<otemp10>;

/** buffer temperature at the bottom (vendor form, register 120) */
@ext(0xac, 0x78, 0x00)
model HcBufferBottomTemp is CrcRead<otemp10>;

/** control voltage at input N1 (vendor form, register 425) */
@ext(0xc9, 0xa9, 0x01)
model HcInputN1Voltage is CrcRead<volt10>;

/** control current at input N1 (vendor form, register 426) */
@ext(0x2d, 0xaa, 0x01)
model HcInputN1Current is CrcRead<milliamp10>;

/** state of input H1 (vendor form, register 2600) */
@ext(0x6e, 0x28, 0x0a)
model HcInputH1State is CrcRead<onoff16>;

/** state of the multifunction output MFA 2 (vendor form, register 2702) */
@ext(0x36, 0x8e, 0x0a)
model HcOutputMFA2State is CrcRead<onoff16>;

/** mixer motor opening (vendor form, register 86) */
@ext(0x5c, 0x56, 0x00)
model HcMixerOpening is CrcRead<onoff16>;

/** mixer motor closing (vendor form, register 87) */
@ext(0x00, 0x57, 0x00)
model HcMixerClosing is CrcRead<onoff16>;

/** state of the module's switched output (vendor form, register 65019) */
@ext(0x45, 0xfb, 0xfd)
model HcVoltageOutputState is CrcRead<voltageOutputState>;

/** outside temperature at the module's sensor input (vendor form, register 12) */
@ext(0x74, 0x0c, 0x00)
model HcModuleOutsideTemp is CrcRead<otemp10>;

// --- memory of the WTC-GB automat R5 (50 00): hypotheses h026 to h030 of the workbench ---

/** hot-water demand of the boiler automat, RAM 0x21 bit 1 */
@inherit(memr)
@ext(0x7d, 0x01, 0x21)
model HcAutomatDHWDemand {
  /** hot-water demand */
  @values(_onoff)
  DHWDemand: BI1;
}

/** heating release of the boiler automat, RAM 0x25 bit 1 */
@inherit(memr)
@ext(0x79, 0x01, 0x25)
model HcAutomatHeatingRelease {
  /** heating release */
  @values(_onoff)
  HeatingRelease: BI1;
}

/** current fault code of the boiler automat, RAM 0x65 */
@inherit(memr)
@ext(0x39, 0x01, 0x65)
model HcAutomatFaultCode {
  /** current fault code, 0 = none */
  FaultCode: UCH;
}

/** hot-water temperature of the boiler automat, RAM 0x6a */
@inherit(memr)
@ext(0x36, 0x01, 0x6a)
model HcAutomatDHWTemp {
  /** hot-water temperature, -40 when no sensor is fitted */
  DHWTemp: temp0s;
}

/** manufacturer settings of the boiler automat (S codes), EEPROM 0x02 to 0x17, raw values */
@inherit(memr)
@ext(0x32, 0xb2, 0x02, 0x92, 0x0e)
model HcManufacturerSettings {
  /** S01 restart option */
  @values(_onoff)
  Restart: BI0;

  /** S03 valve check option */
  @values(_onoff)
  ValveCheck: BI1;

  /** S02 air pressure switch checked during the pre-purge only */
  @values(_onoff)
  AirPressurePrePurgeOnly: BI2;

  /** bit not named by the tool */
  Ukn3: BI3;

  /** S42 air pressure switch option */
  @values(_onoff)
  AirPressureSwitch: BI4;

  /** S43 valve proving option */
  @values(_onoff)
  ValveProving: BI5;

  /** S41 gas pressure switch option */
  @values(_onoff)
  GasPressureSwitch: BI6;

  /** bit not named by the tool */
  Ukn7: BI7;

  /** S21 pre-purge time, raw */
  PrePurgeTime: UCH;

  /** S24 safety time, raw */
  SafetyTime: UCH;

  /** S23 post-purge time, raw */
  PostPurgeTime: UCH;

  /** S22 maximum stabilisation time, raw */
  StabilisationTimeMax: UCH;

  /** S52 pre-purge fan speed, raw */
  PrePurgeSpeed: UCH;

  /** S53 post-purge fan speed, raw */
  PostPurgeSpeed: UCH;

  /** fan configuration byte: S55 pulses per revolution in bits 5 and 6, fan speed sampling flag in bit 7, raw */
  FanConfig: UCH;

  /** S51 upper input limit of the maximum speed, raw */
  MaxSpeedInputLimit: UCH;

  /** limit of the maximum fan speed, no S code, raw */
  MaxSpeedLimit: UCH;

  /** S12 cut-out temperature of the safety temperature limiter, raw */
  STBCutOutTemp: UCH;

  /** S13 cut-out temperature of the temperature monitor, raw */
  TWCutOutTemp: UCH;

  /** S32 ionisation threshold for flame on in operation, raw */
  IonisationOn: UCH;

  /** S33 ionisation threshold for flame off in operation, raw */
  IonisationOff: UCH;

  /** S31 ionisation threshold for flame on at the end of the stabilisation time, raw */
  IonisationStabilisationEnd: UCH;

  /** S44 test time of the valve proving at the pre-purge, raw */
  ValveProvingTimePrePurge: UCH;

  /** S45 test time of the valve proving at the post-purge, raw */
  ValveProvingTimePostPurge: UCH;

  /** LPG byte: S62 start load in bits 0 to 3, S61 load reduction in bits 4 to 7, raw */
  LPGLoad: UCH;

  /** S63 lower load increase in a cascade, raw */
  CascadeLoadIncrease: UCH;

  /** S64 upper load increase with a flue gas damper, raw */
  FlueGasDamperLoadIncrease: UCH;

  /** S34 maximum number of start attempts */
  StartAttemptsMax: UCH;

  /** S11 minimum load, raw */
  MinLoad: UCH;
}

// --- RAM of the older WTC gas automats 03.xx (board 362) and 12.xx (board 366) (50 00):
// hypotheses h031 to h055 of the workbench. No bytes of a read are on record; one owner reports
// that those of 12.xx answer ---

/** standby flag of the boiler automat, RAM 0x20 */
@inherit(memr)
@ext(0x7c, 0x01, 0x20)
model HcGa315AutomatStandby {
  /** standby flag (vendor symbol ESTANDBY) */
  @values(_onoff)
  Standby: BI1;
}

/** demand bits of the boiler automat, RAM 0x21 */
@inherit(memr)
@ext(0x7d, 0x01, 0x21)
model HcGa315AutomatDemandBits {
  /** hot-water demand */
  @values(_onoff)
  DHWDemand: BI1;

  /** winter operation, off = summer (vendor symbol WI_SO) */
  @values(_onoff)
  WinterSummer: BI2;

  /** chimney sweep (vendor symbol TKKB) */
  @values(_onoff)
  ChimneySweep: BI3;
}

/** release bits of the boiler automat, RAM 0x22 */
@inherit(memr)
@ext(0x7e, 0x01, 0x22)
model HcGa315AutomatReleaseBits {
  /** heating release */
  @values(_onoff)
  HeatingRelease: BI3;

  /** flag of the vendor symbol ThFrS_HZ (heating), meaning not known */
  @values(_onoff)
  ThFrSHeating: BI6;

  /** flag of the vendor symbol ThFrS_WW (hot water), meaning not known */
  @values(_onoff)
  ThFrSDHW: BI7;
}

/** inputs of the boiler automat, RAM 0x27 */
@inherit(memr)
@ext(0x7b, 0x01, 0x27)
model HcGa315AutomatInputs {
  /** input H1 */
  @values(_onoff)
  InputH1: BI0;

  /** input H2 (vendor symbol WW_STOP) */
  @values(_onoff)
  InputH2: BI1;

  /** flame */
  @values(_onoff)
  Flame: BI3;
}

/** changeover valve of the boiler automat, RAM 0x28 */
@inherit(memr)
@ext(0x74, 0x01, 0x28)
model HcGa315AutomatChangeoverValve {
  /** changeover valve on hot water (vendor symbol PUWWANF) */
  @values(_onoff)
  ChangeoverValveDHW: BI3;
}

/** outputs of the boiler automat, RAM 0x2b */
@inherit(memr)
@ext(0x77, 0x01, 0x2b)
model HcGa315AutomatOutputs {
  /** gas valve 1 */
  @values(_onoff)
  GasValve1: BI0;

  /** gas valve 2 */
  @values(_onoff)
  GasValve2: BI1;

  /** output MFA (vendor symbol VV) */
  @values(_onoff)
  OutputMFA: BI2;

  /** output VA (vendor symbol VM) */
  @values(_onoff)
  OutputVA: BI3;

  /** pump */
  @values(_onoff)
  Pump: BI6;
}

/** ignition output of the boiler automat, RAM 0x2c */
@inherit(memr)
@ext(0x70, 0x01, 0x2c)
model HcGa315AutomatIgnition {
  /** ignition */
  @values(_onoff)
  Ignition: BI5;
}

/** byte of the boiler automat at RAM 0x5b that the vendor tool shows as hydraulic separator sensor B11, raw */
@inherit(memr)
@ext(0x07, 0x01, 0x5b)
model HcGa315AutomatSeparatorByte {
  /** raw byte (vendor symbol MENU_NR) */
  Value: SCH;
}

/** outside temperature of the boiler automat, RAM 0x5f */
@inherit(memr)
@ext(0x03, 0x01, 0x5f)
model HcGa315AutomatOutsideTemp {
  /** outside temperature, sensor B1 */
  OutsideTemp: temp0s;
}

/** flue gas temperature of the boiler automat, RAM 0x60 */
@inherit(memr)
@ext(0x3c, 0x01, 0x60)
model HcGa315AutomatFlueGasTemp {
  /** flue gas temperature */
  FlueGasTemp: temp0s;
}

/** flow temperature B12 of the boiler automat, RAM 0x64 */
@inherit(memr)
@ext(0x38, 0x01, 0x64)
model HcGa315AutomatSupplyTempB12 {
  /** flow temperature, NTC sensor B12 */
  SupplyTempB12: temp0s;
}

/** buffer temperature of the boiler automat, RAM 0x66 */
@inherit(memr)
@ext(0x3a, 0x01, 0x66)
model HcGa315AutomatBufferTemp {
  /** buffer temperature, sensor B10 */
  BufferTemp: temp0s;
}

/** flow temperature of the boiler automat, RAM 0x68 */
@inherit(memr)
@ext(0x34, 0x01, 0x68)
model HcGa315AutomatSupplyTemp {
  /** flow temperature of the eSTB sensor */
  SupplyTemp: temp0s;
}

/** standby flag of the boiler automat, RAM 0x20 */
@inherit(memr)
@ext(0x7c, 0x01, 0x20)
model HcGa12AutomatStandby {
  /** standby flag (vendor symbol ESTANDBY) */
  @values(_onoff)
  Standby: BI1;
}

/** demand bits of the boiler automat, RAM 0x21 */
@inherit(memr)
@ext(0x7d, 0x01, 0x21)
model HcGa12AutomatDemandBits {
  /** hot-water demand */
  @values(_onoff)
  DHWDemand: BI1;

  /** winter operation, off = summer (vendor symbol WI_SO) */
  @values(_onoff)
  WinterSummer: BI2;

  /** chimney sweep (vendor symbol TKKB) */
  @values(_onoff)
  ChimneySweep: BI3;
}

/** release bits of the boiler automat, RAM 0x22 */
@inherit(memr)
@ext(0x7e, 0x01, 0x22)
model HcGa12AutomatReleaseBits {
  /** heating release */
  @values(_onoff)
  HeatingRelease: BI2;

  /** flag of the vendor symbol ThFrS_HZ (heating), meaning not known */
  @values(_onoff)
  ThFrSHeating: BI5;

  /** flag of the vendor symbol ThFrS_WW (hot water), meaning not known */
  @values(_onoff)
  ThFrSDHW: BI6;
}

/** inputs of the boiler automat, RAM 0x27 */
@inherit(memr)
@ext(0x7b, 0x01, 0x27)
model HcGa12AutomatInputs {
  /** input H1 */
  @values(_onoff)
  InputH1: BI0;

  /** input H2 (vendor symbol WW_STOP) */
  @values(_onoff)
  InputH2: BI1;

  /** flame */
  @values(_onoff)
  Flame: BI3;
}

/** changeover valve of the boiler automat, RAM 0x28 */
@inherit(memr)
@ext(0x74, 0x01, 0x28)
model HcGa12AutomatChangeoverValve {
  /** changeover valve on hot water (vendor symbol PUWWANF) */
  @values(_onoff)
  ChangeoverValveDHW: BI3;
}

/** outputs of the boiler automat, RAM 0x2b */
@inherit(memr)
@ext(0x77, 0x01, 0x2b)
model HcGa12AutomatOutputs {
  /** gas valve 1 */
  @values(_onoff)
  GasValve1: BI0;

  /** gas valve 2 */
  @values(_onoff)
  GasValve2: BI1;

  /** output MFA (vendor symbol VV) */
  @values(_onoff)
  OutputMFA: BI2;

  /** output VA (vendor symbol VM) */
  @values(_onoff)
  OutputVA: BI3;

  /** pump */
  @values(_onoff)
  Pump: BI6;
}

/** ignition output of the boiler automat, RAM 0x2c */
@inherit(memr)
@ext(0x70, 0x01, 0x2c)
model HcGa12AutomatIgnition {
  /** ignition */
  @values(_onoff)
  Ignition: BI5;
}

/** byte of the boiler automat at RAM 0x5b that the vendor tool shows as hydraulic separator sensor B11, raw */
@inherit(memr)
@ext(0x07, 0x01, 0x5b)
model HcGa12AutomatSeparatorByte {
  /** raw byte (vendor symbol MENU_NR) */
  Value: SCH;
}

/** outside temperature of the boiler automat, RAM 0x5f */
@inherit(memr)
@ext(0x03, 0x01, 0x5f)
model HcGa12AutomatOutsideTemp {
  /** outside temperature, sensor B1 */
  OutsideTemp: temp0s;
}

/** flue gas temperature of the boiler automat, RAM 0x60 */
@inherit(memr)
@ext(0x3c, 0x01, 0x60)
model HcGa12AutomatFlueGasTemp {
  /** flue gas temperature */
  FlueGasTemp: temp0s;
}

/** buffer temperature of the boiler automat, RAM 0x66 */
@inherit(memr)
@ext(0x3a, 0x01, 0x66)
model HcGa12AutomatBufferTemp {
  /** buffer temperature, sensor B10 */
  BufferTemp: temp0s;
}

/** flow temperature of the boiler automat, RAM 0x68 */
@inherit(memr)
@ext(0x34, 0x01, 0x68)
model HcGa12AutomatSupplyTemp {
  /** flow temperature of the eSTB sensor */
  SupplyTemp: temp0s;
}

// Batch 6 (h420 to h435): read-only registers the WCM-COM register list and the vendor tool's forms
// name, answered in the register survey of 2026-11-19 (evidence/register-survey/).

/** percent in tenths */
@unit("%")
@divisor(10)
scalar percent10 extends UIN;

enum _moduleInputH1Function {
  StandbyFrostProtection: 0,
  HeatSourceLock: 1,
  CirculationRequest: 2,
}

/** function of input H1 of a heating module */
@values(_moduleInputH1Function)
scalar moduleInputH1Function extends UIN;

enum _presenceOverride {
  Present: 0,
  Absent: 1,
}

/** presence override of a room unit */
@values(_presenceOverride)
scalar presenceOverride extends UIN;

/** short-cycle lock of the boiler automat (P34, register 323) */
@ext(0x9d, 0x43, 0x01)
model HcShortCycleLock is CrcRead<minutes>;

/** maximum hot-water load of the boiler automat (P38, register 345) */
@ext(0xcd, 0x59, 0x01)
model HcMaxDHWLoad is CrcRead<percent10>;

/** hot-water switching differential of a room unit or module (P602, register 320) */
@ext(0x79, 0x40, 0x01)
model HcDHWSwitchDiff is CrcRead<diff10>;

/** maximum hot-water charging time of a module (P604, register 384) */
@ext(0xf1, 0x80, 0x01)
model HcMaxDHWChargingTime is CrcRead<minutes>;

/** circulation temperature of a module (register 1257) */
@ext(0xb4, 0xe9, 0x04)
model HcCirculationTemp is CrcRead<otemp10>;

/** hot-water temperature at a module's sensor input (register 14) */
@ext(0xcc, 0x0e, 0x00)
model HcModuleDHWTemp is CrcRead<otemp10>;

/** function of input H1 of a module (P402, register 2661) */
@ext(0x3e, 0x65, 0x0a)
model HcModuleInputH1Function is CrcRead<moduleInputH1Function>;

/** speed of a module's mixer-circuit pump, in % (vendor form, register 645) */
@ext(0x82, 0x85, 0x02)
model HcMixerPumpPWM is CrcRead<percent>;

/** state of the hot-water charging pump of a module (vendor form, register 83) */
@ext(0x2c, 0x53, 0x00)
model HcChargingPump is CrcRead<onoff16>;

/** state of the circulation pump of a module (vendor form, register 100) */
@ext(0x68, 0x64, 0x00)
model HcCirculationPump is CrcRead<onoff16>;

/** enables the hot-water setpoints of a room unit (register 2585) */
@ext(0xbe, 0x19, 0x0a)
model HcDHWSetpointEnable is CrcRead<onoff16>;

/** presence override of a room unit (register 109) */
@ext(0x6c, 0x6d, 0x00)
model HcPresence is CrcRead<presenceOverride>;

/** register 104 of a room unit, bit 0x40 only: the circuit is a hot-water circuit */
@ext(0x1c, 0x68, 0x00)
@inherit(crcr)
model HcCircuitFlags {
  /** the circuit is a hot-water circuit */
  @values(_onoff)
  DHWCircuit: BI6;

  @maxLength(1)
  ign: IGN;
}

/** start time of the legionella protection of a room unit (P607, register 65012), quarter hours since midnight */
@ext(0xd5, 0xf4, 0xfd)
@inherit(crcr)
model HcLegionellaStartTime {
  value: TTQ;

  @maxLength(1)
  ign: IGN;
}

// Batch 9 (h444): settings of the boiler automat 03.06 no answer on record holds.

/** heating-specialist parameters P13, P14, P15, P17, P18, P23, P30, P33, P35, P70, P72, A7, A8, A9, A12 and A13, EEPROM 0x30 to 0x3b */
@inherit(memr)
@ext(0xf4, 0xb2, 0x30)
model HcGa306InstallerParameters14 {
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

  /** service interval, in burner hours (parameter P70) */
  @unit("h")
  @factor(100)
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
}

// Batch 10 (h445 to h457): the other live values of the boiler window, both older automats alike
// (gas signal: 03.xx only). Place and coding shown by the vendor tool on a simulated bus.

/** ionisation signal of the boiler automat, RAM 0x61 */
@inherit(memr)
@ext(0x3d, 0x01, 0x61)
model HcGaAutomatIonisation {
  /** ionisation signal, raw */
  Ionisation: UCH;
}

/** gas signal of the boiler automat, RAM 0x62 and 0x63 */
@inherit(memr)
@ext(0x8e, 0x11, 0x62)
model HcGaAutomatGasSignal {
  /** gas signal, high byte first, unit not known */
  @divisor(5)
  GasSignal: UIR;
}

/** hot-water temperature of the boiler automat, RAM 0x6a */
@inherit(memr)
@ext(0x36, 0x01, 0x6a)
model HcGaAutomatDHWTemp {
  /** hot-water temperature */
  DHWTemp: temp0s;
}

/** flow and hot-water setpoints of the boiler automat, RAM 0x6e and 0x6f */
@inherit(memr)
@ext(0x82, 0x11, 0x6e)
model HcGaAutomatSetpoints {
  /** flow setpoint */
  SupplySetpoint: temp0;

  /** hot-water setpoint */
  DHWSetpoint: temp0;
}

/** fan speed, set and actual of the boiler automat, RAM 0x70 and 0x71 */
@inherit(memr)
@ext(0x9c, 0x11, 0x70)
model HcGaAutomatFanSpeed {
  /** set fan speed */
  @unit("1/min")
  @factor(30)
  FanSpeedSet: UCH;

  /** actual fan speed */
  @unit("1/min")
  @factor(30)
  FanSpeedActual: UCH;
}

/** fan PWM signal of the boiler automat, RAM 0x77 */
@inherit(memr)
@ext(0x2b, 0x01, 0x77)
model HcGaAutomatFanPWM {
  /** fan PWM signal, raw, 255 = 100 % */
  FanPWM: U1L;
}
