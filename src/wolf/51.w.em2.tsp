import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";
import "./hypotheses_inc.tsp";

using Ebus;
using Ebus.Num;

namespace Wolf;

// Exchange between the room controller (QQ 0x70) and heating module #2 (ZZ 0x51).
namespace em2 {
  // Hypotheses (hypotheses/test-channel.toml of the workbench, h019 to h022, h428, h429, h439 to h441): read-only messages
  // whose meaning comes from the vendor service tool's forms, not from a display comparison.
  // Level NOT_YET_CONFIRMED: hidden from a client without that level.

  /** state of the module's switched output, manual or automatic, off or on; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model VoltageOutputState is Wolf.HcVoltageOutputState;

  /** outside temperature at the module's sensor input, -100.0 when no sensor is fitted; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model OutsideTemp is Wolf.HcModuleOutsideTemp;

  /** hot-water acceptance limit at the module (P134), 0 off; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model DHWAcceptance is Wolf.HcDHWAcceptance;

  /** circulation temperature of the mixer circuit, -100.0 when no sensor is fitted; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model CirculationTemp is Wolf.HcCirculationTemp;

  /** hot-water temperature at the module's sensor input, -100.0 when no sensor is fitted; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model DHWTemp is Wolf.HcModuleDHWTemp;

  /** mixer motor opening */
  model MixerOpening is Wolf.MixerOpening;

  /** mixer motor closing */
  model MixerClosing is Wolf.MixerClosing;

  /** PWM signal of the mixer-circuit pump, in %, 0 with a pump switched in steps; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model MixerPumpPWM is Wolf.HcMixerPumpPWM;

  /** state of the hot-water charging pump at the module; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model ChargingPump is Wolf.HcChargingPump;

  /** state of the circulation pump at the module; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model CirculationPump is Wolf.HcCirculationPump;

  // Settings of the hot-water side of the module. Coding from the vendor's tool (evidence module-hot-water-settings); the
  // first two are written since write-tests-2-2026-12-27, InputH1Function is read only.

  // Written: -10.0 to -1.0, from the vendor form and the manual (83277504 p. 86).
  /** hot-water switching differential (P602), below the setpoint */
  @wcrc(0x40, 0x01)
  @inherit(crcr, crcwi)
  model DHWSwitchDiff {
    @in(false)
    value: diff10;

    @out(true)
    @minValue(-10)
    @maxValue(-1)
    @step(0.5)
    Value: diff10;
  }

  // Written: 0 (off) to 180 in steps of 10, from the vendor form; the same range in the manual (83277504 p. 88).
  /** maximum hot-water charging time (P604), in minutes, 0 = off */
  @wcrc(0x80, 0x01)
  @inherit(crcr, crcwi)
  model MaxDHWChargingTime {
    @in(false)
    value: minutes16;

    @out(true)
    @minValue(0)
    @maxValue(180)
    @step(10)
    Value: minutes16;
  }

  // Written and set back on the bus (evidence write-tests-3-2026-12-27); an effect was not seen.
  /** function of input H1 of the module (P402) */
  @wcrc(0x65, 0x0a)
  @inherit(crcr, crcwi)
  model InputH1Function {
    value: moduleInputH1Function;
  }

  /** room-controller / heating-module exchange */
  @passive
  @qq(0x70)
  @Ebus.example(
    "outside temperature 00 9c: -100.0, the module has no outside sensor",
    "50 14 01 00 05 e6 17 08 ff",
    "00 00 00 19 00 9c 04 96 10"
  )
  model HcMode is Wolf.HcMode;

  // Values and settings of the heating circuit. Settings written since write-tests-2026-12-27 and write-tests-2-2026-12-27 have their range on the write line
  // only: ebusd refuses a value outside it, and the read still shows whatever the device holds. Both fields are named "value" in
  // the CSV.

  /** flow setpoint of the heating circuit */
  @Ebus.example("value 43.0", "50 22 2c 04 00", "ae 01")
  model SupplyHCSetTemp is Wolf.SupplyHCSetTemp;

  /** flow temperature of the heating circuit */
  @Ebus.example("value 42.8", "50 22 90 0f 00", "ac 01")
  model SupplyHCTemp is Wolf.SupplyHCTemp;

  // Written: 0 to 20 in steps of 0.5, as on the room units (83277504 p. 60).
  /** boiler boost offset */
  @wcrc(0x11, 0x01)
  @inherit(crcr, crcwi)
  @Ebus.example("value 2.0", "50 22 ed 11 01", "14 00")
  model BoilerMCBoostTemp {
    @in(false)
    value: diff10;

    @out(true)
    @minValue(0)
    @maxValue(20)
    @step(0.5)
    Value: diff10;
  }

  // Written: 1.0 to 24.0 in whole kelvins, the choices of the vendor form; the same range in the manual (83277504 p. 61).
  /** mixer parameter */
  @wcrc(0x8f, 0x01)
  @inherit(crcr, crcwi)
  @Ebus.example("value 8.0", "50 22 61 8f 01", "50 00")
  model MixerParameter {
    @in(false)
    value: diff10;

    @out(true)
    @minValue(1)
    @maxValue(24)
    @step(1)
    Value: diff10;
  }

  /** state of the mixer-circuit pump */
  @Ebus.example("value on", "50 22 70 52 00", "01 00")
  model MixerPump is Wolf.MixerPump;

  /** state of the H1 digital input: on while its contact is closed */
  @Ebus.example("value off", "50 22 32 29 0a", "00 00")
  model H1Status is Wolf.H1Status;

  // Written: the choices of the panel (83277704 p. 16), not the BoilerStandby of the read list.
  /** operating mode */
  @wcrc(0x12, 0x01)
  @inherit(crcr, crcw)
  @Ebus.example("value HeatingProgram2", "50 22 09 12 01", "0c 00")
  model OperatingMode {
    @in(false)
    value: operatingMode;

    @out(true)
    Value: operatingModeWritten;
  }

  /** floor-drying temperature, 0x8000 when no floor-drying sensor is connected */
  @Ebus.example("value -", "50 22 5e 13 0a", "00 80")
  model FloorDryingTemp is Wolf.FloorDryingTemp;

  /** room-thermostat temperature, 0x8000 when no room thermostat is connected */
  @Ebus.example("value -", "50 22 92 1d 0a", "00 80")
  model RoomThermostatTemp is Wolf.RoomThermostatTemp;

  // Written: -10.0 to 10.0, from the vendor form and the manual (83277504 p. 62).
  /** frost protection temperature of the heating circuit (P466 / P426) */
  @wcrc(0x00, 0x0a)
  @inherit(crcr, crcwi)
  model FrostProtectionTemp {
    @in(false)
    value: otemp10;

    @out(true)
    @minValue(-10)
    @maxValue(10)
    @step(0.5)
    Value: otemp10;
  }

  // Written: the minimum speed to 100, as in the vendor form; the manual prints 50 to 100 (83277504 p. 64).
  /** maximum speed of the heating-circuit pump, in % */
  @wcrc(0x2f, 0x01)
  @inherit(crcr, crcwi)
  model PumpSpeedMax {
    @in(false)
    value: percent16;

    @out(true)
    @minValue(20)
    @maxValue(100)
    @step(1)
    Value: percent16;
  }

  // Written: 20 to the maximum speed, as in the vendor form; the manual prints 20 to 100 (83277504 p. 63).
  /** minimum speed of the heating-circuit pump, in % */
  @wcrc(0x30, 0x01)
  @inherit(crcr, crcwi)
  model PumpSpeedMin {
    @in(false)
    value: percent16;

    @out(true)
    @minValue(20)
    @maxValue(100)
    @step(1)
    Value: percent16;
  }

  /** current day of the screed drying program */
  model ScreedDryingDay is Wolf.ScreedDryingDay;

  // Written: off, day off and 1 to 3 in whole kelvins, the choices of the vendor form; the manual prints 1.0 to 3.0
  // (83277504 p. 82).
  /** room thermostat function of the heating circuit, 1.0 to 3.0 K, 0.0 = day off, -1.0 = off */
  @wcrc(0x1c, 0x0a)
  @inherit(crcr, crcwi)
  model RoomThermostatFunction {
    @in(false)
    value: diff10;

    @out(true)
    @minValue(-1)
    @maxValue(3)
    @step(1)
    Value: diff10;
  }

  // Written: 0.0 (off) to 10.0, as in the vendor form; the user manual prints off, 0.1 to 10.0 and no step (83277704 p. 33).
  /** reduction of the room setpoint while there is a solar yield, 0.0 = off */
  @wcrc(0x81, 0x00)
  @inherit(crcr, crcw)
  model SolarSetpointReduction {
    @in(false)
    value: excess10;

    @out(true)
    @minValue(0)
    @maxValue(10)
    Value: excess10;
  }

  // Written: 1 to 20, from the vendor form and the manual (83277504 p. 85).
  /** proportional room influence, 1 to 20 */
  @wcrc(0x0f, 0x01)
  @inherit(crcr, crcwi)
  model RoomInfluenceP {
    @in(false)
    value: SIN;

    @out(true)
    @minValue(1)
    @maxValue(20)
    @step(1)
    Value: SIN;
  }

  // Read only: a write from ff was acknowledged and not taken, the value read back was the old one (evidence
  // write-tests-2026-12-27, no. 24).
  /** adaptation of the heating curve, off or on */
  model Adaptation is Wolf.Adaptation;

  // Written: -4.0 to 4.0, from the vendor form and the manual (83277504 p. 56).
  /** correction of the outside sensor */
  @wcrc(0x1f, 0x0c)
  @inherit(crcr, crcwi)
  model OutsideSensorCorrection {
    @in(false)
    value: diff10;

    @out(true)
    @minValue(-4)
    @maxValue(4)
    @step(0.5)
    Value: diff10;
  }

  /** how the speed of the heating-circuit pump is set */
  @wcrc(0x21, 0x0c)
  @inherit(crcr, crcwi)
  model PumpSpeedVariant {
    value: pumpSpeedVariant;
  }

  // Written: 8.0 to 60.0, from the vendor form and the manual (83277504 p. 95).
  /** circulation return temperature setpoint */
  @wcrc(0xa9, 0x04)
  @inherit(crcr, crcwi)
  @Ebus.example("value 30.0", "50 22 cc a9 04", "2c 01")
  model CirculationReturnSetTemp {
    @in(false)
    value: otemp10;

    @out(true)
    @minValue(8)
    @maxValue(60)
    @step(0.5)
    Value: otemp10;
  }

  /** software version, major part */
  @Ebus.example("value 372", "50 22 45 99 01", "74 01")
  model VersionMajor is Wolf.UnitVersionMajor;

  /** software version, minor part */
  @Ebus.example("value 3", "50 22 a1 9a 01", "03 00")
  model VersionMinor is Wolf.UnitVersionMinor;

  // Settings of the heating circuit, read and written. The module acknowledges a write from
  // any master. It takes the two flow limits from the address of ebusd as well, the others
  // only from source address 0xff (`write -s ff`).

  /** normal room temperature setpoint */
  @wcrc(0x05, 0x00)
  @inherit(crcr, crcw)
  @Ebus.example("value 21.5", "50 22 70 05 00", "d7 00")
  model RoomNormalTemp {
    @minValue(16)
    @maxValue(35)
    @step(0.5)
    value: otemp10;
  }

  /** setback room temperature setpoint */
  @wcrc(0x08, 0x00)
  @inherit(crcr, crcw)
  @Ebus.example("value 21.5", "50 22 58 08 00", "d7 00")
  model RoomSetbackTemp {
    // 10.0 to 21.5: no range here, a bound of an integer type cannot be fractional
    value: otemp10;
  }

  /** room temperature setpoint of the frost protection */
  @wcrc(0x14, 0x0a)
  @inherit(crcr, crcw)
  @Ebus.example("value 10.0", "50 22 96 14 0a", "64 00")
  model RoomFrostProtectionTemp {
    @minValue(4)
    @maxValue(16)
    @step(0.5)
    value: otemp10;
  }

  /** steepness of the heating curve */
  @wcrc(0x0e, 0x01)
  @inherit(crcr, crcw)
  @Ebus.example("value 10.0", "50 22 cd 0e 01", "64 00")
  model GradientCurve {
    // 2.5 to 40.0: no range here, for the same reason
    @divisor(10)
    value: SIN;
  }

  /** outside temperature of the summer / winter changeover; -40.0 = off */
  @wcrc(0x16, 0x01)
  @inherit(crcr, crcw)
  @Ebus.example("value 20.0", "50 22 25 16 01", "c8 00")
  model SummerWinterChangeOverTemp {
    @in(false)
    @minValue(-40)
    @maxValue(30)
    @step(0.5)
    value: otemp10;

    @out(true)
    @minValue(8)
    @maxValue(30)
    @step(0.5)
    Value: otemp10;
  }

  /** maximum flow temperature */
  @wcrc(0x28, 0x00)
  @inherit(crcr, crcwi)
  @Ebus.example("value 75.0", "50 22 64 28 00", "ee 02")
  model SupplyMaxTemp {
    @minValue(8)
    @maxValue(82)
    @step(0.5)
    value: otemp10;
  }

  /** minimum flow temperature */
  @wcrc(0x2b, 0x01)
  @inherit(crcr, crcwi)
  @Ebus.example("value 8.0", "50 22 81 2b 01", "50 00")
  model SupplyMinTemp {
    @minValue(8)
    @maxValue(82)
    @step(0.5)
    value: otemp10;
  }

  // From the vendor service tool's screens (evidence ebusd-test-session-2026-12-18).

  // Written: 8.0 to 85.0, between the setback flow setpoint and the maximum flow temperature, as in the vendor form; the user manual shows
  // 45.0 to 75.0 (83277704 p. 31). The panel has this setting and the next on its user level; they are written at the level install
  // because the flow limits that bound them are: a client without that level could write them without knowing the bound.
  /** normal flow temperature setpoint */
  @wcrc(0x29, 0x01)
  @inherit(crcr, crcwi)
  model NormalSupplyTemp {
    @in(false)
    value: otemp10;

    @out(true)
    @minValue(8)
    @maxValue(85)
    @step(0.5)
    Value: otemp10;
  }

  // Written: 8.0 to 85.0, between the minimum flow temperature and the normal flow setpoint, as in the vendor form for circuit 2; the user manual shows
  // 8.0 to 75.0 (83277704 p. 32).
  /** setback flow temperature setpoint */
  @wcrc(0x2a, 0x01)
  @inherit(crcr, crcwi)
  model SetbackSupplyTemp {
    @in(false)
    value: otemp10;

    @out(true)
    @minValue(8)
    @maxValue(85)
    @step(0.5)
    Value: otemp10;
  }

  /** level outside the heating times: frost protection or setback */
  @wcrc(0x32, 0x01)
  @inherit(crcr, crcwi)
  model ReducedOperation {
    value: reducedOperation;
  }

  /** control of the heating-circuit pump */
  model PumpControl is Wolf.PumpControl;

  /** use of a solar yield by the heating circuit */
  @wcrc(0xae, 0x06)
  @inherit(crcr, crcwi)
  model SolarYieldHC {
    value: solarYieldHC;
  }
}
