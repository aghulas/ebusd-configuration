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
scalar volt10 extends SIN;

/** current in tenths of a milliampere */
@unit("mA")
@divisor(10)
scalar milliamp10 extends SIN;

enum _voltageOutputState {
  ManualOff: 0,
  ManualOn: 1,
  AutoOff: 2,
  AutoOn: 3,
}

/** state of a switched output, manual or automatic */
@values(_voltageOutputState)
scalar voltageOutputState extends SIN;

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

/** state of the module's switched output (vendor form, register 65019) */
@ext(0x45, 0xfb, 0xfd)
model HcVoltageOutputState is CrcRead<voltageOutputState>;

/** outside temperature at the module's sensor input (vendor form, register 12) */
@ext(0x74, 0x0c, 0x00)
model HcModuleOutsideTemp is CrcRead<otemp10>;

// --- memory of the WTC-GB automat R5 (50 00): hypotheses h026 to h029 of the workbench ---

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

// --- RAM of the older WTC gas automats 03.xx (board 362) and 12.xx (board 366) (50 00):
// hypotheses h031 to h055 of the workbench. A real 03.15 answered the reads of 0x2b, 0x5f, 0x60 and
// 0x68, with the panel beside it: the last three are established and stand in ga315_inc. No bytes
// of 12.xx are on record; one owner reports that its reads answer ---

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

enum _presenceOverride {
  Present: 0,
  Absent: 1,
}

/** presence override of a room unit */
@values(_presenceOverride)
scalar presenceOverride extends SIN;

/** maximum hot-water load of the boiler automat (P38, register 345) */
@ext(0xcd, 0x59, 0x01)
model HcMaxDHWLoad is CrcRead<percent10>;

/** circulation temperature of a module (register 1257) */
@ext(0xb4, 0xe9, 0x04)
model HcCirculationTemp is CrcRead<otemp10>;

/** hot-water temperature at a module's sensor input (register 14) */
@ext(0xcc, 0x0e, 0x00)
model HcModuleDHWTemp is CrcRead<otemp10>;

/** PWM signal of a module's mixer-circuit pump, in % (vendor form, register 645): 0 while a pump switched in steps runs */
@ext(0x82, 0x85, 0x02)
model HcMixerPumpPWM is CrcRead<percent16>;

/** state of the hot-water charging pump of a module (vendor form, register 83) */
@ext(0x2c, 0x53, 0x00)
model HcChargingPump is CrcRead<onoff16>;

/** state of the circulation pump of a module (vendor form, register 100) */
@ext(0x68, 0x64, 0x00)
model HcCirculationPump is CrcRead<onoff16>;

// Off / on up to 4.7.0 (h432, refuted; now h553). A room unit WCM-FS 96.22 without cascade manager
// answers 2, before and during a hot-water push, three units 27.26 behind a manager answer 0: no
// plain off / on, so a number without a value list (evidence ww-push-room-unit).
/** enabling of the hot-water setpoints of a room unit (register 2585), values not known */
@ext(0xbe, 0x19, 0x0a)
model HcDHWSetpointEnable is CrcRead<SIN>;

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
  /** fan PWM signal, raw, 0.4 % a step */
  FanPWM: U1L;
}

// Batch 11 (h458 to h497): what the vendor tool still reads in the memory of the automats, and two
// check boxes of the hot-water tab. Place and coding from its forms and symbol tables; evidence
// remaining-automat-memory of the workbench.

/** fault counters 1 of the boiler automat, codes 66 to 61, EEPROM 0xa2 to 0xab */
@inherit(memr)
@ext(0x5a, 0x92, 0xa2)
model HcGaFaultCounters1 {
  /** number of entries of code 66 */
  Code66: UIN;

  /** number of entries of code 65 */
  Code65: UIN;

  /** number of entries of code 64 */
  Code64: UIN;

  /** number of entries of code 62 */
  Code62: UIN;

  /** number of entries of code 61 */
  Code61: UIN;
}

/** fault counters 2 of the boiler automat, codes 53 to 43, EEPROM 0xac to 0xb5 */
@inherit(memr)
@ext(0x54, 0x92, 0xac)
model HcGaFaultCounters2 {
  /** number of entries of code 53 */
  Code53: UIN;

  /** number of entries of code 52 */
  Code52: UIN;

  /** number of entries of code 51 */
  Code51: UIN;

  /** number of entries of code 44 */
  Code44: UIN;

  /** number of entries of code 43 */
  Code43: UIN;
}

/** fault counters 3 of the boiler automat, codes 42 to 36, EEPROM 0xb6 to 0xbf */
@inherit(memr)
@ext(0x4e, 0x92, 0xb6)
model HcGaFaultCounters3 {
  /** number of entries of code 42 */
  Code42: UIN;

  /** number of entries of code 41 */
  Code41: UIN;

  /** number of entries of code 39 */
  Code39: UIN;

  /** number of entries of code 38 */
  Code38: UIN;

  /** number of entries of code 36 */
  Code36: UIN;
}

/** fault counters 4 of the boiler automat, codes 35 to 30, EEPROM 0xc0 to 0xc9 */
@inherit(memr)
@ext(0x38, 0x92, 0xc0)
model HcGaFaultCounters4 {
  /** number of entries of code 35 */
  Code35: UIN;

  /** number of entries of code 34 */
  Code34: UIN;

  /** number of entries of code 33 */
  Code33: UIN;

  /** number of entries of code 31 */
  Code31: UIN;

  /** number of entries of code 30 */
  Code30: UIN;
}

/** fault counters 5 of the boiler automat, codes 24 to 18, EEPROM 0xca to 0xd3 */
@inherit(memr)
@ext(0x32, 0x92, 0xca)
model HcGaFaultCounters5 {
  /** number of entries of code 24 */
  Code24: UIN;

  /** number of entries of code 23 */
  Code23: UIN;

  /** number of entries of code 22 */
  Code22: UIN;

  /** number of entries of code 21 */
  Code21: UIN;

  /** number of entries of code 18 */
  Code18: UIN;
}

/** fault counters 6 of the boiler automat, codes 16 to 12, EEPROM 0xd4 to 0xdd */
@inherit(memr)
@ext(0x2c, 0x92, 0xd4)
model HcGaFaultCounters6 {
  /** number of entries of code 16 */
  Code16: UIN;

  /** number of entries of code 15 */
  Code15: UIN;

  /** number of entries of code 14 */
  Code14: UIN;

  /** number of entries of code 13 */
  Code13: UIN;

  /** number of entries of code 12 */
  Code12: UIN;
}

/** fault counter 7 of the boiler automat, code 11, EEPROM 0xde to 0xdf */
@inherit(memr)
@ext(0xd6, 0x12, 0xde)
model HcGaFaultCounters7 {
  /** number of entries of code 11 */
  Code11: UIN;
}

/** burner hours counted by the boiler automat since the last service, EEPROM 0x9c to 0x9d */
@inherit(memr)
@ext(0x94, 0x12, 0x9c)
model HcGaAutomatServiceHours {
  @unit("h")
  value: UIN;
}

/** counters of the day and mains switch-ons of the boiler automat, EEPROM 0xe0 to 0xe3 */
@inherit(memr)
@ext(0xd4, 0x32, 0xe0)
model HcGaAutomatEventCounters {
  /** burner hours of the day (vendor symbol EEA_HBRONTAG) */
  @unit("h")
  BurnerHoursToday: UCH;

  /** ignitions of the day, in steps of 4 (vendor symbol EEA_NZUENDTAG) */
  @factor(4)
  IgnitionsToday: UCH;

  /** mains switch-ons (vendor symbol EEA_N_PON) */
  PowerOnCount: UIN;
}

/** operating hours, burner hours and burner starts of the boiler automat, EEPROM 0xeb to 0xf2 */
@inherit(memr)
@ext(0xa7, 0x72, 0xeb)
model HcGaTotalCounters {
  /** hours with the mains on (vendor symbol EEA_H_PON) */
  @unit("h")
  OperatingHours: U3N;

  /** burner hours (vendor symbol EEA_H_BON) */
  @unit("h")
  BurnerHours: UIN;

  /** burner starts (vendor symbol EEA_N_ZUE) */
  BurnerStarts: U3N;
}

/** fault and warning counters, F11, EEPROM 0x352 to 0x353 */
@inherit(memr)
@ext(0xf2, 0x06, 0x03, 0x12, 0x52)
model HcObFaultCounterGroup1 {
  /** number of times fault F11 */
  Fault11: UIN;
}

/** fault and warning counters, F13, W14, F15, W15, F16, EEPROM 0x358 to 0x361 */
@inherit(memr)
@ext(0x08, 0x06, 0x03, 0x92, 0x58)
model HcObFaultCounterGroup2 {
  /** number of times fault F13 */
  Fault13: UIN;

  /** number of times warning W14 */
  Warning14: UIN;

  /** number of times fault F15 */
  Fault15: UIN;

  /** number of times warning W15 */
  Warning15: UIN;

  /** number of times fault F16 */
  Fault16: UIN;
}

/** fault and warning counters, W16, F17, W17, F19, W19, EEPROM 0x362 to 0x36b */
@inherit(memr)
@ext(0x32, 0x06, 0x03, 0x92, 0x62)
model HcObFaultCounterGroup3 {
  /** number of times warning W16 */
  Warning16: UIN;

  /** number of times fault F17 */
  Fault17: UIN;

  /** number of times warning W17 */
  Warning17: UIN;

  /** number of times fault F19 */
  Fault19: UIN;

  /** number of times warning W19 */
  Warning19: UIN;
}

/** fault and warning counters, W43, F21, W21, F22, W22, EEPROM 0x36c to 0x375 */
@inherit(memr)
@ext(0x3c, 0x06, 0x03, 0x92, 0x6c)
model HcObFaultCounterGroup4 {
  /** number of times warning W43 */
  Warning43: UIN;

  /** number of times fault F21 */
  Fault21: UIN;

  /** number of times warning W21 */
  Warning21: UIN;

  /** number of times fault F22 */
  Fault22: UIN;

  /** number of times warning W22 */
  Warning22: UIN;
}

/** fault and warning counters, F23, W24, W25, W27, W28, EEPROM 0x376 to 0x37f */
@inherit(memr)
@ext(0x26, 0x06, 0x03, 0x92, 0x76)
model HcObFaultCounterGroup5 {
  /** number of times fault F23 */
  Fault23: UIN;

  /** number of times warning W24 */
  Warning24: UIN;

  /** number of times warning W25 */
  Warning25: UIN;

  /** number of times warning W27 */
  Warning27: UIN;

  /** number of times warning W28 */
  Warning28: UIN;
}

/** fault and warning counters, F29, F30, F31, F32, W33, EEPROM 0x380 to 0x389 */
@inherit(memr)
@ext(0xd0, 0x06, 0x03, 0x92, 0x80)
model HcObFaultCounterGroup6 {
  /** number of times fault F29 */
  Fault29: UIN;

  /** number of times fault F30 */
  Fault30: UIN;

  /** number of times fault F31 */
  Fault31: UIN;

  /** number of times fault F32 */
  Fault32: UIN;

  /** number of times warning W33 */
  Warning33: UIN;
}

/** fault and warning counters, W34, W35, F36, W36, F37, EEPROM 0x38a to 0x393 */
@inherit(memr)
@ext(0xda, 0x06, 0x03, 0x92, 0x8a)
model HcObFaultCounterGroup7 {
  /** number of times warning W34 */
  Warning34: UIN;

  /** number of times warning W35 */
  Warning35: UIN;

  /** number of times fault F36 */
  Fault36: UIN;

  /** number of times warning W36 */
  Warning36: UIN;

  /** number of times fault F37 */
  Fault37: UIN;
}

/** fault and warning counters, F38, F39, F41, W42, F43, EEPROM 0x394 to 0x39d */
@inherit(memr)
@ext(0xc4, 0x06, 0x03, 0x92, 0x94)
model HcObFaultCounterGroup8 {
  /** number of times fault F38 */
  Fault38: UIN;

  /** number of times fault F39 */
  Fault39: UIN;

  /** number of times fault F41 */
  Fault41: UIN;

  /** number of times warning W42 */
  Warning42: UIN;

  /** number of times fault F43 */
  Fault43: UIN;
}

/** fault and warning counters, F44, F45, F47, F48, F50, EEPROM 0x39e to 0x3a7 */
@inherit(memr)
@ext(0xce, 0x06, 0x03, 0x92, 0x9e)
model HcObFaultCounterGroup9 {
  /** number of times fault F44 */
  Fault44: UIN;

  /** number of times fault F45 */
  Fault45: UIN;

  /** number of times fault F47 */
  Fault47: UIN;

  /** number of times fault F48 */
  Fault48: UIN;

  /** number of times fault F50 */
  Fault50: UIN;
}

/** fault and warning counters, F51, F52, F53, F54, F55, EEPROM 0x3a8 to 0x3b1 */
@inherit(memr)
@ext(0xf8, 0x06, 0x03, 0x92, 0xa8)
model HcObFaultCounterGroup10 {
  /** number of times fault F51 */
  Fault51: UIN;

  /** number of times fault F52 */
  Fault52: UIN;

  /** number of times fault F53 */
  Fault53: UIN;

  /** number of times fault F54 */
  Fault54: UIN;

  /** number of times fault F55 */
  Fault55: UIN;
}

/** fault and warning counters, F56, F57, F58, EEPROM 0x3b2 to 0x3b7 */
@inherit(memr)
@ext(0x6a, 0x06, 0x03, 0x52, 0xb2)
model HcObFaultCounterGroup11 {
  /** number of times fault F56 */
  Fault56: UIN;

  /** number of times fault F57 */
  Fault57: UIN;

  /** number of times fault F58 */
  Fault58: UIN;
}

/** fault and warning counters, F70, F71, EEPROM 0x3c6 to 0x3c9 */
@inherit(memr)
@ext(0x5a, 0x06, 0x03, 0x32, 0xc6)
model HcObFaultCounterGroup12 {
  /** number of times fault F70 */
  Fault70: UIN;

  /** number of times fault F71 */
  Fault71: UIN;
}

/** shut-offs, warm and cold starts of the oil automat, EEPROM 0x336 to 0x33d */
@inherit(memr)
@ext(0xd2, 0x06, 0x03, 0x72, 0x36)
model HcObStartStatistics {
  /** shut-offs, first kind (vendor symbol EEA_N_SHUT_OFF1) */
  ShutOffs1: UIN;

  /** shut-offs, second kind (vendor symbol EEA_N_SHUT_OFF2) */
  ShutOffs2: UIN;

  /** warm starts (vendor symbol EEA_N_WARMSTART) */
  WarmStarts: UIN;

  /** cold starts (vendor symbol EEA_N_KALTSTART) */
  ColdStarts: UIN;
}

/** end-user settings of the boiler automat, EEPROM 0x300 to 0x304 */
@inherit(memr)
@ext(0x68, 0x06, 0x03, 0x42, 0x00)
model HcBcUserSettings {
  /** flow setpoint, normal operation */
  SupplySetpointNormal: temp0;

  /** flow setpoint, setback operation */
  SupplySetpointSetback: temp0;

  /** hot-water setpoint of the automat */
  DHWSetpoint: temp0;

  /** summer/winter byte, raw */
  SummerWinterByte: UCH;

  ign1: IGN;
}

/** counters of wrong addresses and unknown fault codes, EEPROM 0x192 to 0x195 */
@inherit(memr)
@ext(0x2a, 0x06, 0x01, 0x32, 0x92)
model HcBcErrorEventCounters {
  /** wrong addresses (vendor symbol EEA_WRONG_ADR) */
  WrongAddress: UIN;

  /** unknown fault codes (vendor symbol EEA_FCODE_NOT) */
  UnknownFaultCode: UIN;
}

/** place of the newest entry of the fault history of the boiler automat, EEPROM 0x13c */
@inherit(memr)
@ext(0x08, 0x06, 0x01, 0x02, 0x3c)
model HcGaFaultHistoryPointer {
  /** number of the newest entry, 1 to 6 */
  Newest: UCH;
}

/** fault history, entry 1, in memory order of the boiler automat, EEPROM 0x100 to 0x109 */
@inherit(memr)
@ext(0x74, 0x06, 0x01, 0x92, 0x00)
model HcGaFaultHistoryEntry1 {
  /** fault number, 0 for an empty entry */
  Number: UCH;

  /** operating phase at the fault, raw */
  OperatingPhase: BI0_7;

  /** diverter valve at the fault, raw */
  DiverterValveBit: BI7;

  /** load at the fault, raw */
  LoadByte: UCH;

  /** burner run time before the fault, 255 for longer */
  @unit("s")
  BurnerRunTime: UCH;

  /** flow temperature at the fault */
  @unit("°C")
  SupplyTemp: SCH;

  /** flue gas temperature at the fault */
  @unit("°C")
  FlueGasTemp: UCH;

  /** ionisation signal at the fault, raw */
  Ionisation: UCH;

  /** outside temperature at the fault, -40 without a sensor */
  @unit("°C")
  OutsideTemp: SCH;

  /** hot-water temperature at the fault, -40 without a sensor */
  @unit("°C")
  DHWTemp: SCH;

  /** gas valve signal at the fault, raw */
  GasSignalByte: UCH;
}

/** fault history, entry 2, in memory order of the boiler automat, EEPROM 0x10a to 0x113 */
@inherit(memr)
@ext(0x7e, 0x06, 0x01, 0x92, 0x0a)
model HcGaFaultHistoryEntry2 {
  /** fault number, 0 for an empty entry */
  Number: UCH;

  /** operating phase at the fault, raw */
  OperatingPhase: BI0_7;

  /** diverter valve at the fault, raw */
  DiverterValveBit: BI7;

  /** load at the fault, raw */
  LoadByte: UCH;

  /** burner run time before the fault, 255 for longer */
  @unit("s")
  BurnerRunTime: UCH;

  /** flow temperature at the fault */
  @unit("°C")
  SupplyTemp: SCH;

  /** flue gas temperature at the fault */
  @unit("°C")
  FlueGasTemp: UCH;

  /** ionisation signal at the fault, raw */
  Ionisation: UCH;

  /** outside temperature at the fault, -40 without a sensor */
  @unit("°C")
  OutsideTemp: SCH;

  /** hot-water temperature at the fault, -40 without a sensor */
  @unit("°C")
  DHWTemp: SCH;

  /** gas valve signal at the fault, raw */
  GasSignalByte: UCH;
}

/** fault history, entry 3, in memory order of the boiler automat, EEPROM 0x114 to 0x11d */
@inherit(memr)
@ext(0x60, 0x06, 0x01, 0x92, 0x14)
model HcGaFaultHistoryEntry3 {
  /** fault number, 0 for an empty entry */
  Number: UCH;

  /** operating phase at the fault, raw */
  OperatingPhase: BI0_7;

  /** diverter valve at the fault, raw */
  DiverterValveBit: BI7;

  /** load at the fault, raw */
  LoadByte: UCH;

  /** burner run time before the fault, 255 for longer */
  @unit("s")
  BurnerRunTime: UCH;

  /** flow temperature at the fault */
  @unit("°C")
  SupplyTemp: SCH;

  /** flue gas temperature at the fault */
  @unit("°C")
  FlueGasTemp: UCH;

  /** ionisation signal at the fault, raw */
  Ionisation: UCH;

  /** outside temperature at the fault, -40 without a sensor */
  @unit("°C")
  OutsideTemp: SCH;

  /** hot-water temperature at the fault, -40 without a sensor */
  @unit("°C")
  DHWTemp: SCH;

  /** gas valve signal at the fault, raw */
  GasSignalByte: UCH;
}

/** fault history, entry 4, in memory order of the boiler automat, EEPROM 0x11e to 0x127 */
@inherit(memr)
@ext(0x6a, 0x06, 0x01, 0x92, 0x1e)
model HcGaFaultHistoryEntry4 {
  /** fault number, 0 for an empty entry */
  Number: UCH;

  /** operating phase at the fault, raw */
  OperatingPhase: BI0_7;

  /** diverter valve at the fault, raw */
  DiverterValveBit: BI7;

  /** load at the fault, raw */
  LoadByte: UCH;

  /** burner run time before the fault, 255 for longer */
  @unit("s")
  BurnerRunTime: UCH;

  /** flow temperature at the fault */
  @unit("°C")
  SupplyTemp: SCH;

  /** flue gas temperature at the fault */
  @unit("°C")
  FlueGasTemp: UCH;

  /** ionisation signal at the fault, raw */
  Ionisation: UCH;

  /** outside temperature at the fault, -40 without a sensor */
  @unit("°C")
  OutsideTemp: SCH;

  /** hot-water temperature at the fault, -40 without a sensor */
  @unit("°C")
  DHWTemp: SCH;

  /** gas valve signal at the fault, raw */
  GasSignalByte: UCH;
}

/** fault history, entry 5, in memory order of the boiler automat, EEPROM 0x128 to 0x131 */
@inherit(memr)
@ext(0x5c, 0x06, 0x01, 0x92, 0x28)
model HcGaFaultHistoryEntry5 {
  /** fault number, 0 for an empty entry */
  Number: UCH;

  /** operating phase at the fault, raw */
  OperatingPhase: BI0_7;

  /** diverter valve at the fault, raw */
  DiverterValveBit: BI7;

  /** load at the fault, raw */
  LoadByte: UCH;

  /** burner run time before the fault, 255 for longer */
  @unit("s")
  BurnerRunTime: UCH;

  /** flow temperature at the fault */
  @unit("°C")
  SupplyTemp: SCH;

  /** flue gas temperature at the fault */
  @unit("°C")
  FlueGasTemp: UCH;

  /** ionisation signal at the fault, raw */
  Ionisation: UCH;

  /** outside temperature at the fault, -40 without a sensor */
  @unit("°C")
  OutsideTemp: SCH;

  /** hot-water temperature at the fault, -40 without a sensor */
  @unit("°C")
  DHWTemp: SCH;

  /** gas valve signal at the fault, raw */
  GasSignalByte: UCH;
}

/** fault history, entry 6, in memory order of the boiler automat, EEPROM 0x132 to 0x13b */
@inherit(memr)
@ext(0x46, 0x06, 0x01, 0x92, 0x32)
model HcGaFaultHistoryEntry6 {
  /** fault number, 0 for an empty entry */
  Number: UCH;

  /** operating phase at the fault, raw */
  OperatingPhase: BI0_7;

  /** diverter valve at the fault, raw */
  DiverterValveBit: BI7;

  /** load at the fault, raw */
  LoadByte: UCH;

  /** burner run time before the fault, 255 for longer */
  @unit("s")
  BurnerRunTime: UCH;

  /** flow temperature at the fault */
  @unit("°C")
  SupplyTemp: SCH;

  /** flue gas temperature at the fault */
  @unit("°C")
  FlueGasTemp: UCH;

  /** ionisation signal at the fault, raw */
  Ionisation: UCH;

  /** outside temperature at the fault, -40 without a sensor */
  @unit("°C")
  OutsideTemp: SCH;

  /** hot-water temperature at the fault, -40 without a sensor */
  @unit("°C")
  DHWTemp: SCH;

  /** gas valve signal at the fault, raw */
  GasSignalByte: UCH;
}

/** manufacturer settings (S codes, 1/2) of the boiler automat, EEPROM 0x01 to 0x0a */
@inherit(memr)
@ext(0xf9, 0x92, 0x01)
model HcGaManufacturerSettings1 {
  /** S0 option byte, raw */
  Options: UCH;

  /** S24 load reduction with liquid gas, raw */
  GasReduction: BI0_4;

  /** S3 post-purge time, raw: seconds less 0.1 */
  PostPurgeTime: BI4_4;

  /** S2 flame stabilisation time, raw: seconds less 5.1 */
  StabilisationTime: BI0_4;

  /** S17 adaptation of the ionisation controller, raw */
  ControllerAdaptation: BI4_4;

  /** S10 pre- and post-purge speed, raw */
  PurgeSpeed: UCH;

  /** S23 load increase at the bottom in a cascade, raw */
  CascadeIncreaseLow: BI0_4;

  /** S27 safety time, raw */
  SafetyTime: BI4_4;

  /** S8 upper limit of the maximum fan speed */
  @unit("1/min")
  @factor(30)
  SpeedMaxLimit: UCH;

  /** S25 start gradient of the ionisation setpoint, raw */
  StartGradient: BI0_3;

  /** S28 ionisation threshold at the end of the stabilisation, raw */
  StabilisationThreshold: BI3_5;

  /** S6 cut-out temperature of the flow */
  @unit("°C")
  SupplyCutOutTemp: UCH;

  /** S26 ionisation limit for half the gradient, raw */
  HalfGradientLimit: UCH;

  /** S29 load increase at the top in a cascade */
  @unit("1/min")
  @factor(30)
  CascadeIncreaseHigh: BI0_5;

  /** S22 tolerance of the ionisation signal, raw */
  IonisationTolerance: BI5_3;
}

/** manufacturer settings (S codes, 2/2) of the boiler automat, EEPROM 0x0b to 0x14 */
@inherit(memr)
@ext(0xf3, 0x92, 0x0b)
model HcGaManufacturerSettings2 {
  /** S19 linear coefficient of the gas valve */
  GasValveLinear: SCH;

  /** S20 quadratic coefficient of the gas valve */
  GasValveQuadratic: UCH;

  /** S11 proportional part of the fan controller */
  FanControllerP: UCH;

  /** S12 integral part of the fan controller */
  FanControllerI: UCH;

  /** S13 adaptation of the fan controller */
  FanAdaptation: BI0_4;

  /** S14 start signal of the fan, raw */
  FanStartSignal: BI4_4;

  /** S32 load ramp up, raw */
  LoadRampUp: BI0_2;

  /** S30 load limit when modulating up */
  @unit("1/min")
  @factor(120)
  LoadLimitUp: BI2_6;

  /** S33 load ramp down, raw */
  LoadRampDown: BI0_2;

  /** S31 load limit when modulating down */
  @unit("1/min")
  @factor(120)
  LoadLimitDown: BI2_6;

  /** S21 tolerance of the gas valve, raw */
  GasValveTolerance: UCH;

  /** S4 minimum speed, raw */
  SpeedMin: UCH;

  ign1: IGN;
}

/** end-user settings of the boiler automat, EEPROM 0xc3 to 0xca */
@inherit(memr)
@ext(0x8f, 0x72, 0xc3)
model HcObUserSettings {
  /** season of operation: 0 summer, 1 winter */
  SummerWinter: UCH;

  /** byte the tool does not show */
  Ukn1: UCH;

  /** flow setpoint, normal operation */
  @unit("°C")
  SupplySetpointNormal: SCH;

  /** flow setpoint, setback operation */
  @unit("°C")
  SupplySetpointSetback: SCH;

  /** room setpoint, normal operation */
  @unit("°C")
  RoomSetpointNormal: SCH;

  /** room setpoint, setback operation */
  @unit("°C")
  RoomSetpointSetback: SCH;

  /** summer/winter changeover temperature */
  @unit("°C")
  SummerWinterTemp: SCH;

  /** hot-water setpoint of the automat */
  @unit("°C")
  DHWSetpoint: SCH;
}

/** system parameters A4 to A40 of the boiler automat, EEPROM 0xa1 to 0xaa */
@inherit(memr)
@ext(0x59, 0x92, 0xa1)
model HcObInstallerParametersA {
  /** A15 largest difference between flow and return */
  @unit("K")
  SpreadMax: UCH;

  /** A16 largest gradient at the water jacket, raw: scale differs by version */
  GradientMax: UCH;

  /** A18 difference that ends the cycle lock, 2 for none */
  @unit("K")
  CycleLockEndDiff: UCH;

  /** A5 point where stage 2 switches on, raw */
  Stage2On: SCH;

  /** A4 point where stage 2 switches off */
  @unit("%")
  Stage2Off: SCH;

  /** A21 output during the forced part load, stage 1 or 2 */
  PartLoadStage: UCH;

  /** A22 period of the forced part load */
  @unit("s")
  PartLoadTime: UCH;

  /** A40 run time of the diverter valve */
  @unit("s")
  @divisor(10)
  DiverterRunTime: UCH;

  /** A6 symmetric difference for hot water and buffer */
  @unit("K")
  DHWBufferDiff: UCH;

  /** A7 lowest pump output */
  @unit("%")
  PumpOutputMin: UCH;
}

/** inputs of the boiler automat, XRAM 0xe1fe */
@inherit(memr)
@ext(0xc6, 0x06, 0xe1, 0x03, 0xfe)
model HcObAutomatInputs {
  /** input H1 */
  @values(_onoff)
  InputH1: BI0;

  /** input H2 */
  @values(_onoff)
  InputH2: BI1;
}

/** burner inputs and outputs of the boiler automat, XRAM 0xe31d and 0xe31e */
@inherit(memr)
@ext(0xb1, 0x06, 0xe3, 0x13, 0x1d)
model HcObAutomatOutputs {
  /** solenoid valve 1 */
  @values(_onoff)
  SolenoidValve1: BI0;

  /** solenoid valve 2 */
  @values(_onoff)
  SolenoidValve2: BI1;

  /** release by the oil temperature */
  @values(_onoff)
  OilTempRelease: BI3;

  /** air pressure switch */
  @values(_onoff)
  AirPressureSwitch: BI4;

  /** flame signal */
  @values(_onoff)
  Flame: BI5;

  /** alarm of the boiler pump */
  @values(_onoff)
  PumpAlarm: BI6;

  /** anti-siphon valve */
  @values(_onoff)
  AntiSiphonValve: BI1;

  /** ignition output */
  @values(_onoff)
  IgnitionOutput: BI4;

  /** oil gear pump */
  @values(_onoff)
  OilPump: BI5;

  /** nozzle heater */
  @values(_onoff)
  NozzleHeater: BI6;

  /** fan output */
  @values(_onoff)
  Fan: BI7;
}

/** pump and relay outputs of the boiler automat, XRAM 0xe246 */
@inherit(memr)
@ext(0xe6, 0x06, 0xe2, 0x03, 0x46)
model HcObAutomatPumpOutputs {
  /** internal heating pump */
  @values(_onoff)
  HeatingPump: BI0;

  /** output MFA2 */
  @values(_onoff)
  OutputMFA2: BI3;

  /** output MFA1 */
  @values(_onoff)
  OutputMFA1: BI4;

  /** output VA */
  @values(_onoff)
  OutputVA: BI5;
}

/** actual fan speed of the boiler automat, XRAM 0xe312 and 0xe313 */
@inherit(memr)
@ext(0xbe, 0x06, 0xe3, 0x13, 0x12)
model HcObAutomatFanSpeed {
  /** fan speed */
  @unit("1/min")
  Value: UIN;
}

/** flow setpoint in force of the boiler automat, XRAM 0xe462 and 0xe463 */
@inherit(memr)
@ext(0x1e, 0x06, 0xe4, 0x13, 0x62)
model HcObAutomatSupplySetpoint {
  /** flow setpoint in force */
  @unit("°C")
  @divisor(10)
  Value: SIN;
}

/** burner cycle lock of the boiler automat, XRAM 0xf0b3 and 0xf0b4 */
@inherit(memr)
@ext(0xe7, 0x13, 0xb3)
model HcBcAutomatCycleLock {
  /** burner cycle lock */
  @unit("min")
  @divisor(60)
  Value: UIR;
}

/** burner cycle lock of the boiler automat, XRAM 0xf05a and 0xf05b */
@inherit(memr)
@ext(0x0e, 0x13, 0x5a)
model HcGa12AutomatCycleLock {
  /** burner cycle lock */
  @unit("min")
  @divisor(60)
  Value: UIR;
}

/** burner cycle lock of the boiler automat, XRAM 0xff08 and 0xff09 */
@inherit(memr)
@ext(0x5c, 0x13, 0x08)
model HcGa315AutomatCycleLock {
  /** burner cycle lock */
  @unit("min")
  @divisor(60)
  Value: UIR;
}

/** hot-water setpoint in force of the boiler automat, RAM 0x6f */
@inherit(memr)
@ext(0x33, 0x01, 0x6f)
model HcBcAutomatDHWSetpoint {
  /** hot-water setpoint in force */
  @unit("°C")
  Value: SCH;
}

/** ionisation setpoint in force, raw of the boiler automat, RAM 0xed */
@inherit(memr)
@ext(0xb1, 0x01, 0xed)
model HcGa12AutomatIonisationSetpoint {
  /** ionisation setpoint in force, raw */
  Value: UCH;
}

/** signal of the heating pump of the boiler automat, RAM 0xdc */
@inherit(memr)
@ext(0x80, 0x01, 0xdc)
model HcGa12AutomatPumpSignal {
  /** signal of the heating pump */
  @unit("%")
  Value: UCH;
}

/** ionisation setpoint in force, raw of the boiler automat, RAM 0xc4 */
@inherit(memr)
@ext(0x98, 0x01, 0xc4)
model HcGa315AutomatIonisationSetpoint {
  /** ionisation setpoint in force, raw */
  Value: UCH;
}

/** signal of the heating pump of the boiler automat, RAM 0xb3 */
@inherit(memr)
@ext(0xef, 0x01, 0xb3)
model HcGa315AutomatPumpSignal {
  /** signal of the heating pump */
  @unit("%")
  Value: UCH;
}

/** flow temperature B12 of the boiler automat, RAM 0x7d */
@inherit(memr)
@ext(0x21, 0x01, 0x7d)
model HcGa12AutomatSupplyTempB12 {
  /** flow temperature, NTC sensor B12 */
  SupplyTempB12: temp0s;
}

/** gas signal of the boiler automat, RAM 0x79 and 0x7a */
@inherit(memr)
@ext(0x95, 0x11, 0x79)
model HcGa12AutomatGasSignal {
  /** gas signal, high byte first */
  @unit("%")
  @divisor(60)
  GasSignal: UIR;
}

/** burner load of the boiler automat, XRAM 0xf059 */
@inherit(memr)
@ext(0xbd, 0x03, 0x59)
model HcGa12AutomatLoad {
  /** burner load */
  @unit("%")
  Load: UCH;
}

/** range of the pump signal of the boiler automat, RAM 0xb2 and 0xb3 */
@inherit(memr)
@ext(0x5e, 0x11, 0xb2)
model HcGa12AutomatPumpSignalRange {
  /** lowest pump signal */
  @unit("%")
  Lowest: UCH;

  /** highest pump signal */
  @unit("%")
  Highest: UCH;
}

/** burner load of the boiler automat, XRAM 0xff07 */
@inherit(memr)
@ext(0xe3, 0x03, 0x07)
model HcGa315AutomatLoad {
  /** burner load */
  @unit("%")
  Load: UCH;
}

/** range of the pump signal of the boiler automat, RAM 0x89 and 0x8a */
@inherit(memr)
@ext(0x65, 0x11, 0x89)
model HcGa315AutomatPumpSignalRange {
  /** lowest pump signal */
  @unit("%")
  Lowest: SCH;

  /** highest pump signal */
  @unit("%")
  Highest: UCH;
}

/** water jacket temperature (info value i29) of the boiler automat, XRAM 0xe31a */
@inherit(memr)
@ext(0x06, 0x06, 0xe3, 0x03, 0x1a)
model HcObAutomatWaterJacketTemp {
  /** water jacket temperature */
  @unit("°C")
  Value: SCH;
}

/** outlet temperature B12 (info value i35) of the boiler automat, XRAM 0xe3d2 and 0xe3d3 */
@inherit(memr)
@ext(0x7e, 0x06, 0xe3, 0x13, 0xd2)
model HcObAutomatOutletTemp {
  /** outlet temperature B12 */
  @unit("°C")
  @divisor(10)
  Value: SIN;
}

enum _solarYieldDHW {
  Off: 0,
  DHWNormal: 1,
  DHWMax: 2,
}

/** use of a solar yield for the hot water */
@values(_solarYieldDHW)
scalar solarYieldDHW extends SIN;

enum _solarYieldDHWCondition {
  Never: 0,
  DemandCovered: 512,
  OverTemperature: 1024,
  Both: 1536,
}

/** when a solar yield is used for the hot water */
@values(_solarYieldDHWCondition)
scalar solarYieldDHWCondition extends SIN;

/** use of a solar yield for the hot water, register 1712 */
@ext(0x7a, 0xb0, 0x06)
model HcSolarYieldDHW is CrcRead<solarYieldDHW>;

/** when a solar yield is used for the hot water, register 1713 */
@ext(0x26, 0xb1, 0x06)
model HcSolarYieldDHWCondition is CrcRead<solarYieldDHWCondition>;

enum _hcCascadeBoiler {
  A: 0,
  B: 1,
  C: 2,
  D: 3,
  E: 4,
}

/** boiler of a cascade of up to five, by its letter; C to E by the order of the list, not seen on a display */
@values(_hcCascadeBoiler)
scalar hcCascadeBoiler extends SIN;

/** boiler sequence 1, third position, register 64972 */
@ext(0x01, 0xcc, 0xfd)
model HcBoilerSequence1Third is CrcRead<hcCascadeBoiler>;

/** boiler sequence 1, fourth position, register 64973 */
@ext(0x5d, 0xcd, 0xfd)
model HcBoilerSequence1Fourth is CrcRead<hcCascadeBoiler>;

/** boiler sequence 2, third position, register 64982 */
@ext(0x51, 0xd6, 0xfd)
model HcBoilerSequence2Third is CrcRead<hcCascadeBoiler>;

/** boiler sequence 2, fourth position, register 64983 */
@ext(0x0d, 0xd7, 0xfd)
model HcBoilerSequence2Fourth is CrcRead<hcCascadeBoiler>;

/** boiler sequence 1, fifth position, register 64974 */
@ext(0xb9, 0xce, 0xfd)
model HcBoilerSequence1Fifth is CrcRead<hcCascadeBoiler>;

/** boiler sequence 2, fifth position, register 64984 */
@ext(0x9d, 0xd8, 0xfd)
model HcBoilerSequence2Fifth is CrcRead<hcCascadeBoiler>;

/** number of days */
@unit("days")
scalar hcDays extends SIN;

/** start temperature of the screed drying, register 443 */
@ext(0xc1, 0xbb, 0x01)
model HcScreedStartTemp is CrcRead<otemp10>;

/** days at the start temperature of the screed drying, functional heating, register 444 */
@ext(0x09, 0xbc, 0x01)
model HcScreedStartDays is CrcRead<hcDays>;

/** maximum temperature of the functional heating of the screed, register 2204 */
@ext(0x3c, 0x9c, 0x08)
model HcScreedFunctionalMaxTemp is CrcRead<otemp10>;

/** days at the maximum temperature of the functional heating of the screed, register 2205 */
@ext(0x60, 0x9d, 0x08)
model HcScreedFunctionalMaxDays is CrcRead<hcDays>;

/** cooling days of the functional heating of the screed, register 2206 */
@ext(0x84, 0x9e, 0x08)
model HcScreedFunctionalCoolingDays is CrcRead<hcDays>;

/** heating-up days of the curing heating of the screed, register 2207 */
@ext(0xd8, 0x9f, 0x08)
model HcScreedCuringHeatingDays is CrcRead<hcDays>;

/** maximum temperature of the curing heating of the screed, register 2208 */
@ext(0xc4, 0xa0, 0x08)
model HcScreedCuringMaxTemp is CrcRead<otemp10>;

/** days at the maximum temperature of the curing heating of the screed, register 2209 */
@ext(0x98, 0xa1, 0x08)
model HcScreedCuringMaxDays is CrcRead<hcDays>;

/** cooling days of the curing heating of the screed, register 2210 */
@ext(0x7c, 0xa2, 0x08)
model HcScreedCuringCoolingDays is CrcRead<hcDays>;

// Batch 17 (h579 to h619): the boiler automat 02.16 (table 0002360 of the vendor tool), in 08.w.ga216.
// Evidence wtc15a-sw0216-forum-reads. What differs from the later WTC-A automats has a template here.

/** Gas type of a WTC-A automat 02.16 (parameter P11): the top bit of EEPROM 0x19. */
enum _gasTypeGa216 {
  liquefiedGas: 0,
  naturalGas: 1,
}

/** Hot-water switching difference P51 of a WTC-A automat 02.16 in K: the byte is the size of a negative value. */
enum _dhwSwitchDiffGa216 {
  `-1`: 1,
  `-2`: 2,
  `-3`: 3,
  `-4`: 4,
  `-5`: 5,
  `-6`: 6,
  `-7`: 7,
  `-8`: 8,
  `-9`: 9,
  `-10`: 10,
}

/** Hysteresis P61 of a combi boiler with the automat 02.16 in K: the raw value is the size of a negative one. */
enum _comfortHysteresisGa216 {
  `-15`: 15,
  `-16`: 16,
  `-17`: 17,
  `-18`: 18,
  `-19`: 19,
  `-20`: 20,
  `-21`: 21,
  `-22`: 22,
  `-23`: 23,
  `-24`: 24,
  `-25`: 25,
  `-26`: 26,
  `-27`: 27,
  `-28`: 28,
  `-29`: 29,
  `-30`: 30,
}

/** Function of the input H1 (P15) of a WTC-A automat 02.16: 2 is the heat exchanger function. */
enum _inputH1FunctionGa216 {
  HeatingRelease: 0,
  HeatingReducedNormal: 1,
  HeatExchanger: 2,
  StandbyFrostProtection: 3,
}

/** release bits of the boiler automat, RAM 0x22 */
@inherit(memr)
@ext(0x7e, 0x01, 0x22)
model HcGa216AutomatReleaseBits {
  /** heating release */
  @values(_onoff)
  HeatingRelease: BI2;

  /** flag of the vendor symbol ThFrS_HZ (heating), meaning not known */
  @values(_onoff)
  ThFrSHeating: BI4;

  /** flag of the vendor symbol DL_Comfort (combi boiler), meaning not known */
  @values(_onoff)
  ComfortFlag: BI5;

  /** flag of the vendor symbol ThFrS_WW (hot water), meaning not known */
  @values(_onoff)
  ThFrSDHW: BI6;

  /** flag of the vendor symbol DL_Zapfen (combi boiler), meaning not known */
  @values(_onoff)
  DrawOffFlag: BI7;
}

/** fan speed, set and actual of the boiler automat, RAM 0x70 and 0x71 */
@inherit(memr)
@ext(0x9c, 0x11, 0x70)
model HcGa216AutomatFanSpeed {
  /** set fan speed */
  @unit("1/min")
  @factor(60)
  FanSpeedSet: UCH;

  /** actual fan speed */
  @unit("1/min")
  @factor(60)
  FanSpeedActual: UCH;
}

/** fan PWM signal of the boiler automat, RAM 0x7c */
@inherit(memr)
@ext(0x20, 0x01, 0x7c)
model HcGa216AutomatFanPWM {
  /** fan PWM signal, raw, 0.4 % a step */
  FanPWM: U1L;
}

/** burner load of the boiler automat, XRAM 0xff09 */
@inherit(memr)
@ext(0xed, 0x03, 0x09)
model HcGa216AutomatLoad {
  /** burner load */
  @unit("%")
  Load: UCH;
}

/** burner cycle lock of the boiler automat, XRAM 0xff0a and 0xff0b */
@inherit(memr)
@ext(0x5e, 0x13, 0x0a)
model HcGa216AutomatCycleLock {
  /** burner cycle lock */
  @unit("min")
  @divisor(60)
  Value: UIR;
}

/** fault counters 1 of the boiler automat, codes 68 to 62, EEPROM 0xa7 to 0xb0 */
@inherit(memr)
@ext(0x5f, 0x92, 0xa7)
model HcGa216FaultCounters1 {
  /** number of entries of code 68 */
  Code68: UIN;

  /** number of entries of code 66 */
  Code66: UIN;

  /** number of entries of code 65 */
  Code65: UIN;

  /** number of entries of code 64 */
  Code64: UIN;

  /** number of entries of code 62 */
  Code62: UIN;
}

/** fault counters 2 of the boiler automat, codes 61 to 44, EEPROM 0xb1 to 0xba */
@inherit(memr)
@ext(0x49, 0x92, 0xb1)
model HcGa216FaultCounters2 {
  /** number of entries of code 61 */
  Code61: UIN;

  /** number of entries of code 53 */
  Code53: UIN;

  /** number of entries of code 52 */
  Code52: UIN;

  /** number of entries of code 51 */
  Code51: UIN;

  /** number of entries of code 44 */
  Code44: UIN;
}

/** fault counters 3 of the boiler automat, codes 43 to 36, EEPROM 0xbb to 0xc4 */
@inherit(memr)
@ext(0x43, 0x92, 0xbb)
model HcGa216FaultCounters3 {
  /** number of entries of code 43 */
  Code43: UIN;

  /** number of entries of code 42 */
  Code42: UIN;

  /** number of entries of code 41 */
  Code41: UIN;

  /** number of entries of code 37 */
  Code37: UIN;

  /** number of entries of code 36 */
  Code36: UIN;
}

/** fault counters 4 of the boiler automat, codes 35 to 31, EEPROM 0xc5 to 0xce */
@inherit(memr)
@ext(0x3d, 0x92, 0xc5)
model HcGa216FaultCounters4 {
  /** number of entries of code 35 */
  Code35: UIN;

  /** number of entries of code 34 */
  Code34: UIN;

  /** number of entries of code 33 */
  Code33: UIN;

  /** number of entries of code 32 */
  Code32: UIN;

  /** number of entries of code 31 */
  Code31: UIN;
}

/** fault counters 5 of the boiler automat, codes 24 to 16, EEPROM 0xcf to 0xd8 */
@inherit(memr)
@ext(0x37, 0x92, 0xcf)
model HcGa216FaultCounters5 {
  /** number of entries of code 24 */
  Code24: UIN;

  /** number of entries of code 23 */
  Code23: UIN;

  /** number of entries of code 22 */
  Code22: UIN;

  /** number of entries of code 21 */
  Code21: UIN;

  /** number of entries of code 16 */
  Code16: UIN;
}

/** fault counters 6 of the boiler automat, codes 15 to 11, EEPROM 0xd9 to 0xe2 */
@inherit(memr)
@ext(0x21, 0x92, 0xd9)
model HcGa216FaultCounters6 {
  /** number of entries of code 15 */
  Code15: UIN;

  /** number of entries of code 14 */
  Code14: UIN;

  /** number of entries of code 13 */
  Code13: UIN;

  /** number of entries of code 12 */
  Code12: UIN;

  /** number of entries of code 11 */
  Code11: UIN;
}

/** burner hours counted by the boiler automat since the last service, EEPROM 0xa3 to 0xa4 */
@inherit(memr)
@ext(0xab, 0x12, 0xa3)
model HcGa216AutomatServiceHours {
  @unit("h")
  value: UIN;
}

/** counters of the day and mains switch-ons of the boiler automat, EEPROM 0xe3 to 0xe6 */
@inherit(memr)
@ext(0xd7, 0x32, 0xe3)
model HcGa216AutomatEventCounters {
  /** burner hours of the day (vendor symbol EEA_HBRONTAG) */
  @unit("h")
  BurnerHoursToday: UCH;

  /** ignitions of the day, in steps of 4 (vendor symbol EEA_NZUENDTAG) */
  @factor(4)
  IgnitionsToday: UCH;

  /** mains switch-ons (vendor symbol EEA_N_PON) */
  PowerOnCount: UIN;
}

/** operating hours, burner hours and burner starts of the boiler automat, EEPROM 0xee to 0xf5 */
@inherit(memr)
@ext(0xa2, 0x72, 0xee)
model HcGa216TotalCounters {
  /** hours with the mains on (vendor symbol EEA_H_PON) */
  @unit("h")
  OperatingHours: U3N;

  /** burner hours (vendor symbol EEA_H_BON) */
  @unit("h")
  BurnerHours: UIN;

  /** burner starts (vendor symbol EEA_N_ZUE) */
  BurnerStarts: U3N;
}

/** place of the newest entry of the fault history of the boiler automat, EEPROM 0x9f */
@inherit(memr)
@ext(0x27, 0x02, 0x9f)
model HcGa216FaultHistoryPointer {
  /** number of the newest entry, 1 to 6 */
  Newest: UCH;
}

/** fault history, entry 6, in memory order of the boiler automat, EEPROM 0x95 to 0x9e */
@inherit(memr)
@ext(0x6d, 0x92, 0x95)
model HcGa216FaultHistoryEntry6 {
  /** fault number, 0 for an empty entry */
  Number: UCH;

  /** operating phase at the fault, raw */
  OperatingPhase: BI0_7;

  /** diverter valve at the fault, raw */
  DiverterValveBit: BI7;

  /** load at the fault, raw */
  LoadByte: UCH;

  /** burner run time before the fault, 255 for longer */
  @unit("s")
  BurnerRunTime: UCH;

  /** flow temperature at the fault */
  @unit("°C")
  SupplyTemp: SCH;

  /** flue gas temperature at the fault */
  @unit("°C")
  FlueGasTemp: UCH;

  /** ionisation signal at the fault, raw */
  Ionisation: UCH;

  /** outside temperature at the fault, -40 without a sensor */
  @unit("°C")
  OutsideTemp: SCH;

  /** hot-water temperature at the fault, -40 without a sensor */
  @unit("°C")
  DHWTemp: SCH;

  /** gas valve signal at the fault, raw */
  GasSignalByte: UCH;
}

/** fault history, entry 5, in memory order of the boiler automat, EEPROM 0x8b to 0x94 */
@inherit(memr)
@ext(0x73, 0x92, 0x8b)
model HcGa216FaultHistoryEntry5 {
  /** fault number, 0 for an empty entry */
  Number: UCH;

  /** operating phase at the fault, raw */
  OperatingPhase: BI0_7;

  /** diverter valve at the fault, raw */
  DiverterValveBit: BI7;

  /** load at the fault, raw */
  LoadByte: UCH;

  /** burner run time before the fault, 255 for longer */
  @unit("s")
  BurnerRunTime: UCH;

  /** flow temperature at the fault */
  @unit("°C")
  SupplyTemp: SCH;

  /** flue gas temperature at the fault */
  @unit("°C")
  FlueGasTemp: UCH;

  /** ionisation signal at the fault, raw */
  Ionisation: UCH;

  /** outside temperature at the fault, -40 without a sensor */
  @unit("°C")
  OutsideTemp: SCH;

  /** hot-water temperature at the fault, -40 without a sensor */
  @unit("°C")
  DHWTemp: SCH;

  /** gas valve signal at the fault, raw */
  GasSignalByte: UCH;
}

/** fault history, entry 4, in memory order of the boiler automat, EEPROM 0x81 to 0x8a */
@inherit(memr)
@ext(0x79, 0x92, 0x81)
model HcGa216FaultHistoryEntry4 {
  /** fault number, 0 for an empty entry */
  Number: UCH;

  /** operating phase at the fault, raw */
  OperatingPhase: BI0_7;

  /** diverter valve at the fault, raw */
  DiverterValveBit: BI7;

  /** load at the fault, raw */
  LoadByte: UCH;

  /** burner run time before the fault, 255 for longer */
  @unit("s")
  BurnerRunTime: UCH;

  /** flow temperature at the fault */
  @unit("°C")
  SupplyTemp: SCH;

  /** flue gas temperature at the fault */
  @unit("°C")
  FlueGasTemp: UCH;

  /** ionisation signal at the fault, raw */
  Ionisation: UCH;

  /** outside temperature at the fault, -40 without a sensor */
  @unit("°C")
  OutsideTemp: SCH;

  /** hot-water temperature at the fault, -40 without a sensor */
  @unit("°C")
  DHWTemp: SCH;

  /** gas valve signal at the fault, raw */
  GasSignalByte: UCH;
}

/** fault history, entry 3, in memory order of the boiler automat, EEPROM 0x77 to 0x80 */
@inherit(memr)
@ext(0x8f, 0x92, 0x77)
model HcGa216FaultHistoryEntry3 {
  /** fault number, 0 for an empty entry */
  Number: UCH;

  /** operating phase at the fault, raw */
  OperatingPhase: BI0_7;

  /** diverter valve at the fault, raw */
  DiverterValveBit: BI7;

  /** load at the fault, raw */
  LoadByte: UCH;

  /** burner run time before the fault, 255 for longer */
  @unit("s")
  BurnerRunTime: UCH;

  /** flow temperature at the fault */
  @unit("°C")
  SupplyTemp: SCH;

  /** flue gas temperature at the fault */
  @unit("°C")
  FlueGasTemp: UCH;

  /** ionisation signal at the fault, raw */
  Ionisation: UCH;

  /** outside temperature at the fault, -40 without a sensor */
  @unit("°C")
  OutsideTemp: SCH;

  /** hot-water temperature at the fault, -40 without a sensor */
  @unit("°C")
  DHWTemp: SCH;

  /** gas valve signal at the fault, raw */
  GasSignalByte: UCH;
}

/** fault history, entry 2, in memory order of the boiler automat, EEPROM 0x6d to 0x76 */
@inherit(memr)
@ext(0x95, 0x92, 0x6d)
model HcGa216FaultHistoryEntry2 {
  /** fault number, 0 for an empty entry */
  Number: UCH;

  /** operating phase at the fault, raw */
  OperatingPhase: BI0_7;

  /** diverter valve at the fault, raw */
  DiverterValveBit: BI7;

  /** load at the fault, raw */
  LoadByte: UCH;

  /** burner run time before the fault, 255 for longer */
  @unit("s")
  BurnerRunTime: UCH;

  /** flow temperature at the fault */
  @unit("°C")
  SupplyTemp: SCH;

  /** flue gas temperature at the fault */
  @unit("°C")
  FlueGasTemp: UCH;

  /** ionisation signal at the fault, raw */
  Ionisation: UCH;

  /** outside temperature at the fault, -40 without a sensor */
  @unit("°C")
  OutsideTemp: SCH;

  /** hot-water temperature at the fault, -40 without a sensor */
  @unit("°C")
  DHWTemp: SCH;

  /** gas valve signal at the fault, raw */
  GasSignalByte: UCH;
}

/** fault history, entry 1, in memory order of the boiler automat, EEPROM 0x63 to 0x6c */
@inherit(memr)
@ext(0x9b, 0x92, 0x63)
model HcGa216FaultHistoryEntry1 {
  /** fault number, 0 for an empty entry */
  Number: UCH;

  /** operating phase at the fault, raw */
  OperatingPhase: BI0_7;

  /** diverter valve at the fault, raw */
  DiverterValveBit: BI7;

  /** load at the fault, raw */
  LoadByte: UCH;

  /** burner run time before the fault, 255 for longer */
  @unit("s")
  BurnerRunTime: UCH;

  /** flow temperature at the fault */
  @unit("°C")
  SupplyTemp: SCH;

  /** flue gas temperature at the fault */
  @unit("°C")
  FlueGasTemp: UCH;

  /** ionisation signal at the fault, raw */
  Ionisation: UCH;

  /** outside temperature at the fault, -40 without a sensor */
  @unit("°C")
  OutsideTemp: SCH;

  /** hot-water temperature at the fault, -40 without a sensor */
  @unit("°C")
  DHWTemp: SCH;

  /** gas valve signal at the fault, raw */
  GasSignalByte: UCH;
}

/** heating-specialist parameters P11, P21, P31, P32, P34, P36, P37, P40, P41, P42, P43 and P51, EEPROM 0x17 to 0x22 */
@inherit(memr)
@ext(0xd3, 0xb2, 0x17)
model HcGa216InstallerParameters17 {
  /** maximum flow temperature (parameter P31) */
  SupplyMaxTemp: temp0;

  /** flow switching difference (parameter P32) */
  @unit("K")
  SupplySwitchDiff: UCH;

  /** burner short-cycle lock (parameter P34) */
  @unit("min")
  BurnerBlockingTime: BI0_4;

  /** gas type (parameter P11) */
  @values(_gasTypeGa216)
  GasType: BI7;

  @maxLength(2)
  ign1: IGN;

  /** minimum boiler rating (parameter P36) */
  @values(_ratingPercent)
  @unit("%")
  LoadMin: U1L;

  @maxLength(1)
  ign2: IGN;

  /** maximum rating in heating operation (parameter P37) */
  @values(_ratingPercent)
  @unit("%")
  LoadMaxHeating: U1L;

  /** pump run-on time after heating operation (parameter P41) */
  @unit("min")
  PumpRunOnHeating: BI0_6;

  /** building type, 0 or 1 (parameter P21) */
  BuildingType: BI6;

  /** continuous run of the pump in heating operation (parameter P40) */
  @values(_onoff)
  PumpContinuous: BI7;

  /** minimum pump rating (parameter P42) */
  PumpLoadMin: percent0;

  /** maximum pump rating (parameter P43) */
  PumpLoadMax: percent0;

  /** hot-water switching difference (parameter P51), as the panel shows it */
  @values(_dhwSwitchDiffGa216)
  @unit("K")
  DHWSwitchDiff: UCH;
}

/** heating-specialist parameters P20, P22, P38, P39, P50, P52, P53, P60, P61 and P62, EEPROM 0x23 to 0x2e */
@inherit(memr)
@ext(0xe7, 0xb2, 0x23)
model HcGa216InstallerParameters18 {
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
  ign1: IGN;

  /** maximum hot-water load time (parameter P52) */
  @unit("min")
  DHWLoadTimeMax: UCH;

  @maxLength(2)
  ign2: IGN;

  /** comfort temperature of a combi boiler (parameter P60) */
  ComfortTemp: temp0;

  /** hot-water reduction in setback (parameter P53): the panel shows it negative, 15 is -15 K */
  @values(_storageSetbackGa)
  @unit("K")
  DHWSetbackReduction: UCH;

  /** hysteresis of a combi boiler (parameter P61), as the panel shows it */
  @values(_comfortHysteresisGa216)
  @unit("K")
  ComfortHysteresis: BI0_7;

  /** booster function of a combi boiler (parameter P62) */
  @values(_onoff)
  ComfortBooster: BI7;

  /** steepness of the heating curve (parameter P22) */
  @divisor(2)
  GradientCurve: UCH;

  /** outside sensor correction (parameter P20) */
  OutsideTempCorrection: temp0sk;
}

/** heating-specialist parameters P13, P14, P15, P16, P17, P18, P23, P30, P33, P35, P70, A7 and the rating at ignition, EEPROM 0x30 to 0x3b */
@inherit(memr)
@ext(0xf4, 0xb2, 0x30)
model HcGa216InstallerParameters19 {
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
  @values(_inputH1FunctionGa216)
  FunctionH1: BI0_3;

  /** time factor of the heat exchanger function of the input H1 (parameter P16) */
  @unit("min")
  HeatExchangerTime: BI3_5;

  /** special level in heating operation (parameter P18) */
  SpecialLevelTemp: temp0;

  /** service interval, in burner hours (parameter P70) */
  @values(_serviceIntervalGa)
  @unit("h")
  ServiceInterval: UCH;

  /** flue gas temperature at which the burner is switched off (parameter P33) */
  FlueGasSafetyTemp: temp0;

  // The number of this parameter is not established for this software (A8 on the later ones).
  /** boiler rating at ignition */
  @values(_ratingPercent)
  @unit("%")
  IgnitionLoad: U1L;

  /** minimum flow temperature (parameter P30) */
  SupplyMinTemp: temp0;

  /** maximum spread between flow and flue gas temperature (parameter A7) */
  @unit("K")
  FlowFlueGasSpreadMax: UCH;

  @maxLength(2)
  ign1: IGN;

  /** function of the output MFA (parameter P13) */
  @values(_outputFunctionGa)
  FunctionMFA: BI0_4;

  /** function of the output VA (parameter P14) */
  @values(_outputFunctionGa)
  FunctionVA: BI4_4;
}

// --- Batch 17, second participant f6 of the automat 02.16: what the vendor tool's window of the heating circuits reads ---

/** heat demand of heating circuits 1 to 8 in the boiler automat, XRAM 0xbb to 0xc2 */
@inherit(memr)
@ext(0xab, 0x73, 0xbb)
model HcGa216CircuitDemands {
  /** heat demand of heating circuit 1 */
  Demand1: temp0;

  /** heat demand of heating circuit 2 */
  Demand2: temp0;

  /** heat demand of heating circuit 3 */
  Demand3: temp0;

  /** heat demand of heating circuit 4 */
  Demand4: temp0;

  /** heat demand of heating circuit 5 */
  Demand5: temp0;

  /** heat demand of heating circuit 6 */
  Demand6: temp0;

  /** heat demand of heating circuit 7 */
  Demand7: temp0;

  /** heat demand of heating circuit 8 */
  Demand8: temp0;
}

/** state of heating circuits 1 to 8 in the boiler automat, XRAM 0xac to 0xb3 */
@inherit(memr)
@ext(0xbc, 0x73, 0xac)
model HcGa216CircuitStates {
  /** setpoint command of heating circuit 1: 30 at the command, less one every half minute, 0 without a command */
  Countdown1: BI0_5;

  /** release of the hot water by heating circuit 1 */
  @values(_onoff)
  DHWRelease1: BI6;

  /** release of heating by heating circuit 1 */
  @values(_onoff)
  HeatingRelease1: BI7;

  /** setpoint command of heating circuit 2: 30 at the command, less one every half minute, 0 without a command */
  Countdown2: BI0_5;

  /** release of the hot water by heating circuit 2 */
  @values(_onoff)
  DHWRelease2: BI6;

  /** release of heating by heating circuit 2 */
  @values(_onoff)
  HeatingRelease2: BI7;

  /** setpoint command of heating circuit 3: 30 at the command, less one every half minute, 0 without a command */
  Countdown3: BI0_5;

  /** release of the hot water by heating circuit 3 */
  @values(_onoff)
  DHWRelease3: BI6;

  /** release of heating by heating circuit 3 */
  @values(_onoff)
  HeatingRelease3: BI7;

  /** setpoint command of heating circuit 4: 30 at the command, less one every half minute, 0 without a command */
  Countdown4: BI0_5;

  /** release of the hot water by heating circuit 4 */
  @values(_onoff)
  DHWRelease4: BI6;

  /** release of heating by heating circuit 4 */
  @values(_onoff)
  HeatingRelease4: BI7;

  /** setpoint command of heating circuit 5: 30 at the command, less one every half minute, 0 without a command */
  Countdown5: BI0_5;

  /** release of the hot water by heating circuit 5 */
  @values(_onoff)
  DHWRelease5: BI6;

  /** release of heating by heating circuit 5 */
  @values(_onoff)
  HeatingRelease5: BI7;

  /** setpoint command of heating circuit 6: 30 at the command, less one every half minute, 0 without a command */
  Countdown6: BI0_5;

  /** release of the hot water by heating circuit 6 */
  @values(_onoff)
  DHWRelease6: BI6;

  /** release of heating by heating circuit 6 */
  @values(_onoff)
  HeatingRelease6: BI7;

  /** setpoint command of heating circuit 7: 30 at the command, less one every half minute, 0 without a command */
  Countdown7: BI0_5;

  /** release of the hot water by heating circuit 7 */
  @values(_onoff)
  DHWRelease7: BI6;

  /** release of heating by heating circuit 7 */
  @values(_onoff)
  HeatingRelease7: BI7;

  /** setpoint command of heating circuit 8: 30 at the command, less one every half minute, 0 without a command */
  Countdown8: BI0_5;

  /** release of the hot water by heating circuit 8 */
  @values(_onoff)
  DHWRelease8: BI6;

  /** release of heating by heating circuit 8 */
  @values(_onoff)
  HeatingRelease8: BI7;
}

/** flow setpoint of the whole system in the boiler automat, XRAM 0xc3 */
@inherit(memr)
@ext(0x27, 0x03, 0xc3)
model HcGa216SystemSetpoint {
  /** flow setpoint of the whole system */
  SystemSetpoint: temp0;
}
