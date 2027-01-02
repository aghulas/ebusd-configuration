import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";

using Ebus;
using Ebus.Num;
using Ebus.Str;

namespace Wolf;

// Device with software 4241 (hardware 5100) at slave 0x15 and at 0xf6, masters 0x10 and 0xf1: a WCM-SOL solar controller, most
// probably. Inferred from its version (a WCM-COM reports a WCM-SOL as software 342, as a room unit 27.xx is 327) and from the registers
// it broadcasts, those of the solar form of the vendor's service tool; the type byte of its scan answer is not on record. It is
// no system manager WCM-KA: the two are never installed together, and share the addresses.
// ebusd reads the ID of both as "w", so without this file it takes 15.w.ka, the system manager's, with its settings and
// their write lines. This one wins by its software condition. Established is only what the one log on record shows: the status the boiler sends
// to this device. Every read is a hypothesis (h661 to h711): the solar window of the vendor's tool on a simulated module, no answer of a real one.
// Third-party data, read only. Evidence: wcm-sol-identification, wcm-sol-window-simulated-2026-12-31.
enum _solarOperatingState {
  Stagnation: 0,
  CollectorFrostProtection: 1,
  SolarManualMode: 2,
  SolarEmergencyMode: 3,
  PumpStandstillProtection: 4,
  WorkingPointReferencing: 5,
  CurveReferencing: 6,
  NoSolarGain: 7,
  NoSolarYield: 8,
  SolarGain: 9,
  SolarRecooling: 10,
  CollectorProtection: 11,
  DifferenceControlPhase: 12,
  SolarStabilisation: 13,
  SolarYield: 14,
  SolarControl: 15,
}

enum _solarOutputFunction {
  OutputLockout: 0,
  DHWPump: 1,
  CirculationPump: 2,
  FeedPump: 3,
}

enum _solarTankType {
  TankWASol: 1,
  TankWESC: 2,
}

enum _antifreezeShare {
  Antifreeze30: 0,
  Antifreeze45: 1,
}

/** solar operating state */
@values(_solarOperatingState)
scalar solarOperatingState extends UIN;

/** output VA function */
@values(_solarOutputFunction)
scalar solarOutputFunction extends UIN;

/** solar storage tank type */
@values(_solarTankType)
scalar solarTankType extends UIN;

/** antifreeze concentration */
@values(_antifreezeShare)
scalar antifreezeShare extends UIN;

/** flow rate */
@unit("l/min")
@divisor(100)
scalar solarFlowRate extends UIN;

/** power */
@unit("kW")
@divisor(1000)
scalar solarPower extends UIN;

/** power */
@unit("W")
scalar watts extends UIN;

@zz(0x15)
namespace wcmsol {
  /** status of the first boiler */
  @passive
  @qq(0x03)
  @zz(0x10)
  @Ebus.example(
    "oil boiler 05.10 with the burner off, outsidetemp -4.0",
    "50 0a 01 00 00 50 00 52 ff 60 00 fc 80 fd 08"
  )
  model Boiler1Status is Wolf.Status;

  // Hypotheses: the registers the solar window of the vendor's tool reads with the service 09 02 at f6. The tabs of the yields by day and
  // month need a selector written first and are left out, as are the hot-water settings, which that window never asked for.
  // Evidence: wcm-sol-window-simulated-2026-12-31.
  @zz(0xf6)
  @base(0x09, 0x02)
  model svcr {}

  /** collector temperature T1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x29, 0x0a, 0x02)
  @inherit(svcr)
  model CollectorTemp {
    value: otemp10;
  }

  /** reference temperature T2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x2a, 0x0a, 0x02)
  @inherit(svcr)
  model ReferenceTemp {
    value: otemp10;
  }

  /** solar flow temperature T3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x2b, 0x0a, 0x02)
  @inherit(svcr)
  model SolarFlowTemp {
    value: otemp10;
  }

  /** solar return temperature T4; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x2c, 0x0a, 0x02)
  @inherit(svcr)
  model SolarReturnTemp {
    value: otemp10;
  }

  /** buffer temperature top B10; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x76, 0x00, 0x02)
  @inherit(svcr)
  model BufferTopTemp {
    value: otemp10;
  }

  /** buffer temperature bottom B11; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x78, 0x00, 0x02)
  @inherit(svcr)
  model BufferBottomTemp {
    value: otemp10;
  }

  /** solar flow rate; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x82, 0x00, 0x02)
  @inherit(svcr)
  model SolarFlowRate {
    value: solarFlowRate;
  }

  /** solar power; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0xdb, 0x01, 0x02)
  @inherit(svcr)
  model SolarPower {
    value: solarPower;
  }

  /** solar power, damped; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0xaa, 0x06, 0x02)
  @inherit(svcr)
  model SolarPowerDamped {
    value: solarPower;
  }

  /** solar pump power; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0xd5, 0x02, 0x02)
  @inherit(svcr)
  model SolarPumpPower {
    value: percent16;
  }

  /** system setpoint; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x02, 0x00, 0x02)
  @inherit(svcr)
  model SystemSetpoint {
    value: otemp10;
  }

  /** fault number; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x01, 0x00, 0x02)
  @inherit(svcr)
  model FaultNumber {
    value: UIN;
  }

  /** output VA state; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0xf0, 0xfd, 0x02)
  @inherit(svcr)
  model OutputVAState {
    value: onoff16;
  }

  /** solar operating state; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0xf1, 0x02, 0x02)
  @inherit(svcr)
  model OperatingState {
    value: solarOperatingState;
  }

  /** solar surplus and overtemperature; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x8e, 0x13, 0x02)
  @inherit(svcr)
  model SurplusBits {
    /** solar surplus for heating */
    @values(_onoff)
    SurplusHeating: BI1;

    /** overtemperature heating */
    @values(_onoff)
    OvertempHeating: BI2;

    // ends the first byte: without the last bit ebusd reads the next two fields from it again
    Ukn1: BI7;

    /** solar surplus for hot water */
    @values(_onoff)
    SurplusDHW: BI1;

    /** overtemperature hot water */
    @values(_onoff)
    OvertempDHW: BI2;
  }

  /** solar heat accepted by; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0xf4, 0x02, 0x02)
  @inherit(svcr)
  model HeatAcceptance {
    /** hot water */
    @values(_onoff)
    AcceptanceDHW: BI2;

    /** heating */
    @values(_onoff)
    AcceptanceHeating: BI3;

    @maxLength(1)
    Ukn1: IGN;
  }

  /** fitted sensors; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x10, 0x00, 0x02)
  @inherit(svcr)
  model FittedSensors {
    /** sensor T1 */
    @values(_onoff)
    SensorT1: BI0;

    /** sensor T2 */
    @values(_onoff)
    SensorT2: BI1;

    /** sensor T3 */
    @values(_onoff)
    SensorT3: BI2;

    /** sensor B10 */
    @values(_onoff)
    SensorB10: BI3;

    /** sensor B11 */
    @values(_onoff)
    SensorB11: BI4;

    /** sensor T4 */
    @values(_onoff)
    SensorT4: BI5;

    @maxLength(1)
    Ukn1: IGN;
  }

  /** output VA function; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0xf1, 0xfd, 0x02)
  @inherit(svcr)
  model OutputVAFunction {
    value: solarOutputFunction;
  }

  /** solar storage tank type; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0xc1, 0x03, 0x02)
  @inherit(svcr)
  model SolarTankType {
    value: solarTankType;
  }

  /** number of collectors; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0xd9, 0x02, 0x02)
  @inherit(svcr)
  model CollectorCount {
    value: UIN;
  }

  /** buffer switching difference; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0xe2, 0xfd, 0x02)
  @inherit(svcr)
  model BufferSwitchDiff {
    value: excess10;
  }

  /** buffer boost; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0xe3, 0xfd, 0x02)
  @inherit(svcr)
  model BufferBoost {
    value: excess10;
  }

  /** changeover temperature P2/P1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0xc1, 0x06, 0x02)
  @inherit(svcr)
  model PumpChangeoverTemp {
    value: otemp10;
  }

  /** minimum solar flow rate; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0xc2, 0x06, 0x02)
  @inherit(svcr)
  model MinSolarFlowRate {
    value: solarFlowRate;
  }

  /** maximum solar flow rate; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0xc3, 0x06, 0x02)
  @inherit(svcr)
  model MaxSolarFlowRate {
    value: solarFlowRate;
  }

  /** collector frost protection limit; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0xbb, 0x03, 0x02)
  @inherit(svcr)
  model CollectorFrostProtectionTemp {
    value: otemp10;
  }

  /** antifreeze concentration; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0xad, 0x09, 0x02)
  @inherit(svcr)
  model AntifreezeShare {
    value: antifreezeShare;
  }

  /** switch-off power of the difference control; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0xb5, 0x03, 0x02)
  @inherit(svcr)
  model DTRMinSolarPower {
    value: watts;
  }

  /** switch-on threshold of the difference control; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0xb7, 0x03, 0x02)
  @inherit(svcr)
  model DTRSwitchOnThreshold {
    value: otemp10;
  }

  /** switch-on difference of the difference control; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x94, 0x01, 0x02)
  @inherit(svcr)
  model DTRSwitchOnDiff {
    value: excess10;
  }

  /** setpoint of the difference T3 - T2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0xb8, 0x01, 0x02)
  @inherit(svcr)
  model DTRDiffSetpoint {
    value: excess10;
  }

  /** switch-off difference of the difference control; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x95, 0x01, 0x02)
  @inherit(svcr)
  model DTRSwitchOffDiff {
    value: excess10;
  }

  /** solar surplus temperature; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0xb4, 0x03, 0x02)
  @inherit(svcr)
  model SolarSurplusTemp {
    value: otemp10;
  }

  /** re-cooling function; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0xbc, 0x03, 0x02)
  @inherit(svcr)
  model RecoolingFunction {
    value: onoff16;
  }

  /** solar priority over heating, 0 = off; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0xb2, 0x03, 0x02)
  @inherit(svcr)
  model SolarPriorityHeating {
    value: solarPower;
  }

  /** solar priority over hot water, 0 = off; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0xb3, 0x03, 0x02)
  @inherit(svcr)
  model SolarPriorityDHW {
    value: solarPower;
  }

  /** minimum separator temperature; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0xfb, 0x09, 0x02)
  @inherit(svcr)
  model MinSeparatorTemp {
    value: otemp10;
  }

  /** maximum separator temperature; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0xfa, 0x09, 0x02)
  @inherit(svcr)
  model MaxSeparatorTemp {
    value: otemp10;
  }

  /** separator boost; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0xe8, 0xfd, 0x02)
  @inherit(svcr)
  model SeparatorBoost {
    value: excess10;
  }

  /** burner modulation on B10; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0xc6, 0x06, 0x02)
  @inherit(svcr)
  model BurnerModulationB10 {
    value: onoff16;
  }

  /** shutdown difference; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0xe9, 0xfd, 0x02)
  @inherit(svcr)
  model ShutdownDiff {
    value: excess10;
  }

  /** collector temperature for stagnation; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0xf6, 0x02, 0x02)
  @inherit(svcr)
  model StagnationCollectorTemp {
    value: otemp10;
  }

  /** maximum flow sensor temperature; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x47, 0x06, 0x02)
  @inherit(svcr)
  model MaxFlowSensorTemp {
    value: otemp10;
  }

  /** maximum tank temperature, WA-Sol; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0xbb, 0x06, 0x02)
  @inherit(svcr)
  model MaxTankTempWASol {
    value: otemp10;
  }

  /** maximum tank temperature, WES-C; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0xba, 0x06, 0x02)
  @inherit(svcr)
  model MaxTankTempWESC {
    value: otemp10;
  }

  /** minimum solar pump power; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x48, 0x06, 0x02)
  @inherit(svcr)
  model MinSolarPumpPower {
    value: percent16;
  }

  /** maximum solar pump power; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x49, 0x06, 0x02)
  @inherit(svcr)
  model MaxSolarPumpPower {
    value: percent16;
  }

  /** flow control, P part; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0xbf, 0x06, 0x02)
  @inherit(svcr)
  model FlowControlP {
    value: UIN;
  }

  /** flow control, I part; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0xc0, 0x06, 0x02)
  @inherit(svcr)
  model FlowControlI {
    value: UIN;
  }

  /** difference control, P part; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x25, 0x13, 0x02)
  @inherit(svcr)
  model DTRControlP {
    value: UIN;
  }

  /** difference control, I part; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x26, 0x13, 0x02)
  @inherit(svcr)
  model DTRControlI {
    value: UIN;
  }
}
