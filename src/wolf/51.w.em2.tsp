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

  // Settings of the hot-water side of the module, read only. Coding from the vendor's tool (evidence
  // module-hot-water-settings).

  /** hot-water switching differential (P602), below the setpoint */
  model DHWSwitchDiff is Wolf.UnitDHWSwitchDiff;

  /** maximum hot-water charging time (P604), in minutes, 0 = off */
  model MaxDHWChargingTime is Wolf.ModuleMaxDHWChargingTime;

  /** function of input H1 of the module (P402) */
  model InputH1Function is Wolf.ModuleInputH1Function;

  /** room-controller / heating-module exchange */
  @passive
  @qq(0x70)
  @Ebus.example(
    "outside temperature 00 9c: -100.0, the module has no outside sensor",
    "50 14 01 00 05 e6 17 08 ff",
    "00 00 00 19 00 9c 04 96 10"
  )
  model HcMode is Wolf.HcMode;

  // Values of the heating circuit, read side only.

  /** flow setpoint of the heating circuit */
  @Ebus.example("value 43.0", "50 22 2c 04 00", "ae 01")
  model SupplyHCSetTemp is Wolf.SupplyHCSetTemp;

  /** flow temperature of the heating circuit */
  @Ebus.example("value 42.8", "50 22 90 0f 00", "ac 01")
  model SupplyHCTemp is Wolf.SupplyHCTemp;

  /** boiler boost offset */
  @Ebus.example("value 2.0", "50 22 ed 11 01", "14 00")
  model BoilerMCBoostTemp is Wolf.BoilerMCBoostTemp;

  /** mixer parameter */
  @Ebus.example("value 8.0", "50 22 61 8f 01", "50 00")
  model MixerParameter is Wolf.MixerParameter;

  /** state of the mixer-circuit pump */
  @Ebus.example("value on", "50 22 70 52 00", "01 00")
  model MixerPump is Wolf.MixerPump;

  /** state of the H1 digital input: on while its contact is closed */
  @Ebus.example("value off", "50 22 32 29 0a", "00 00")
  model H1Status is Wolf.H1Status;

  /** operating mode */
  @Ebus.example("value HeatingProgram2", "50 22 09 12 01", "0c 00")
  model OperatingMode is Wolf.OperatingMode;

  /** floor-drying temperature, 0x8000 when no floor-drying sensor is connected */
  @Ebus.example("value -", "50 22 5e 13 0a", "00 80")
  model FloorDryingTemp is Wolf.FloorDryingTemp;

  /** room-thermostat temperature, 0x8000 when no room thermostat is connected */
  @Ebus.example("value -", "50 22 92 1d 0a", "00 80")
  model RoomThermostatTemp is Wolf.RoomThermostatTemp;

  /** frost protection temperature of the heating circuit (P466 / P426) */
  model FrostProtectionTemp is Wolf.FrostProtectionTemp;

  /** maximum speed of the heating-circuit pump, in % */
  model PumpSpeedMax is Wolf.PumpSpeedMax;

  /** minimum speed of the heating-circuit pump, in % */
  model PumpSpeedMin is Wolf.PumpSpeedMin;

  /** current day of the screed drying program */
  model ScreedDryingDay is Wolf.ScreedDryingDay;

  /** room thermostat function of the heating circuit, 1.0 to 3.0 K, 0.0 = day off, -1.0 = off */
  model RoomThermostatFunction is Wolf.RoomThermostatFunction;

  /** reduction of the room setpoint while there is a solar yield, 0.0 = off */
  model SolarSetpointReduction is Wolf.SolarSetpointReduction;

  /** proportional room influence, 1 to 20 */
  model RoomInfluenceP is Wolf.RoomInfluenceP;

  /** adaptation of the heating curve, off or on */
  model Adaptation is Wolf.Adaptation;

  /** correction of the outside sensor */
  model OutsideSensorCorrection is Wolf.OutsideSensorCorrection;

  /** how the speed of the heating-circuit pump is set */
  model PumpSpeedVariant is Wolf.PumpSpeedVariant;

  /** circulation return temperature setpoint */
  @Ebus.example("value 30.0", "50 22 cc a9 04", "2c 01")
  model CirculationReturnSetTemp is Wolf.CirculationReturnSetTemp;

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

  // Read only, from the vendor service tool's screens (evidence ebusd-test-session-2026-12-18).

  /** normal flow temperature setpoint */
  model NormalSupplyTemp is Wolf.NormalSupplyTemp;

  /** setback flow temperature setpoint */
  model SetbackSupplyTemp is Wolf.SetbackSupplyTemp;

  /** level outside the heating times: frost protection or setback */
  model ReducedOperation is Wolf.ReducedOperation;

  /** control of the heating-circuit pump */
  model PumpControl is Wolf.PumpControl;

  /** use of a solar yield by the heating circuit */
  model SolarYieldHC is Wolf.SolarYieldHC;
}
