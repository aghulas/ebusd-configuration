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
