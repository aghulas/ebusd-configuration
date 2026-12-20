import "@ebusd/ebus-typespec";
import "../_templates.tsp";
import "./_templates.tsp";

using Ebus;
using Ebus.Num;

namespace Wolf;

// Templates of read-only messages whose meaning is a hypothesis taken from the vendor service
// tool's forms, recorded in hypotheses/test-channel.toml of the workbench with the panel value
// that settles it. Each message made from them carries the user level NOT_YET_CONFIRMED (as the
// unconfirmed Vaillant definitions do), so that only a client granted that level sees it. A
// confirmed one moves to wtc_inc.tsp with an evidence record and loses the level; a refuted one
// is removed.

/** value in tenths */
@divisor(10)
scalar tenths extends SIN;

/** delay in seconds */
@unit("s")
scalar delaySeconds extends UIN;

/** room thermostat function of a heating circuit (vendor form, register 2588) */
@ext(0xce, 0x1c, 0x0a)
model HcRoomThermostatFunction is CrcRead<tenths>;

enum _hcInputH1Function {
  StandbyFrostProtection: 0,
  SetbackLevel: 1,
  NormalLevel: 2,
}

/** function of input H1 of a room unit */
@values(_hcInputH1Function)
scalar hcInputH1Function extends UIN;

/** function of input H1 (vendor form, register 2651) */
@ext(0x7e, 0x5b, 0x0a)
model HcInputH1Function is CrcRead<hcInputH1Function>;

/** delay WTC (vendor form, register 1556) */
@ext(0x9a, 0x14, 0x06)
model HcWTCDelay is CrcRead<delaySeconds>;

enum _hcScreedDrying {
  DryingOff: 0,
  FunctionalHeating: 1,
  CuringHeating: 2,
  FunctionalThenCuringHeating: 3,
}

/** screed drying function of a heating circuit */
@values(_hcScreedDrying)
scalar hcScreedDrying extends UIN;

/** screed drying function (vendor form, register 282) */
@ext(0x51, 0x1a, 0x01)
model HcScreedDryingFunction is CrcRead<hcScreedDrying>;

// Batch 2 (h006 to h025): registers the vendor tool asks for, read through ebusd on
// 2026-12-18 and 2026-12-19 (09 02) with an answer, whose meaning only the tool's forms give.

/** voltage in tenths of a volt */
@unit("V")
@divisor(10)
scalar volt10 extends UIN;

/** current in tenths of a milliampere */
@unit("mA")
@divisor(10)
scalar milliamp10 extends UIN;

/** raw value divided by 5 */
@divisor(5)
scalar fifths extends UIN;

enum _pumpSpeedVariant {
  ByOperatingLevel: 0,
  ByCurve: 1,
}

/** how the speed of a heating-circuit pump is set */
@values(_pumpSpeedVariant)
scalar pumpSpeedVariant extends UIN;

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

/** state of the multifunction output MFA 1 (vendor form, register 65010) */
@ext(0x41, 0xf2, 0xfd)
model HcOutputMFA1State is CrcRead<onoff16>;

/** state of the multifunction output MFA 2 (vendor form, register 2702) */
@ext(0x36, 0x8e, 0x0a)
model HcOutputMFA2State is CrcRead<onoff16>;

/** state of the variable output VA (vendor form, register 65008) */
@ext(0xf9, 0xf0, 0xfd)
model HcOutputVAState is CrcRead<onoff16>;

/** reduction of the room setpoint while there is a solar yield (vendor form, register 129) */
@ext(0xac, 0x81, 0x00)
model HcSolarSetpointReduction is CrcRead<excess10>;

/** proportional room influence (vendor form, register 271) */
@ext(0x91, 0x0f, 0x01)
model HcRoomInfluenceP is CrcRead<UIN>;

/** adaptation of the heating curve (vendor form, register 277) */
@ext(0xc1, 0x15, 0x01)
model HcAdaptation is CrcRead<onoff16>;

/** correction of the outside sensor (vendor form, register 3103) */
@ext(0x2c, 0x1f, 0x0c)
model HcOutsideSensorCorrection is CrcRead<diff10>;

/** how the speed of the heating-circuit pump is set (vendor form, register 3105) */
@ext(0x6c, 0x21, 0x0c)
model HcPumpSpeedVariant is CrcRead<pumpSpeedVariant>;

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

/** fault code of the room unit (vendor form, register 1) */
@ext(0x5c, 0x01, 0x00)
model HcErrorStatus is CrcRead<UIN>;

/** switch-on advance (vendor form, register 2418) */
@ext(0x45, 0x72, 0x09)
model HcSwitchOnAdvance is CrcRead<fifths>;

/** start optimisation the room unit currently applies (vendor form, register 315) */
@ext(0x31, 0x3b, 0x01)
model HcCurrentStartOptimisation is CrcRead<minutes>;
