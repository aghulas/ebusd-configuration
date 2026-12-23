import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";
import "./hypotheses_inc.tsp";

using Ebus;
using Ebus.Num;

namespace Wolf;

// Exchange between the room controller (QQ 0x70) and heating module #2 (ZZ 0x51).
namespace em2 {
  // Hypotheses (hypotheses/test-channel.toml of the workbench, h002, h014 to h022, h420 to h431, h439 to h441): read-only messages
  // whose meaning comes from the vendor service tool's forms, not from a display comparison.
  // Level NOT_YET_CONFIRMED: hidden from a client without that level.

  /** state of the module's switched output, manual or automatic, off or on; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model VoltageOutputState is Wolf.HcVoltageOutputState;

  /** outside temperature at the module's sensor input, -100.0 when no sensor is fitted; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model OutsideTemp is Wolf.HcModuleOutsideTemp;

  /** hot-water switching differential (P602), below the setpoint; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model DHWSwitchDiff is Wolf.HcDHWSwitchDiff;

  /** frost protection temperature of the heating circuit (P466 / P426); hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FrostProtectionTemp is Wolf.HcFrostProtectionTemp;

  /** maximum speed of the heating-circuit pump, in %; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model PumpSpeedMax is Wolf.HcPumpSpeedMax;

  /** minimum speed of the heating-circuit pump, in %; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model PumpSpeedMin is Wolf.HcPumpSpeedMin;

  /** maximum hot-water charging time, in minutes, 0 = off; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model MaxDHWChargingTime is Wolf.HcMaxDHWChargingTime;

  /** circulation temperature of the mixer circuit, -100.0 when no sensor is fitted; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model CirculationTemp is Wolf.HcCirculationTemp;

  /** hot-water temperature at the module's sensor input, -100.0 when no sensor is fitted; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model DHWTemp is Wolf.HcModuleDHWTemp;

  /** function of input H1 of the module; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model InputH1Function is Wolf.HcModuleInputH1Function;

  /** current day of the screed drying program, 0 to 7; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model ScreedDryingDay is Wolf.HcScreedDryingDay;

  /** room thermostat function of the heating circuit, raw value divided by 10; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model RoomThermostatFunction is Wolf.HcRoomThermostatFunction;

  /** reduction of the room setpoint while there is a solar yield, 0.0 = off; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model SolarSetpointReduction is Wolf.HcSolarSetpointReduction;

  /** proportional room influence, index in the vendor form's list of 20 entries; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model RoomInfluenceP is Wolf.HcRoomInfluenceP;

  /** adaptation of the heating curve, off or on; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model Adaptation is Wolf.HcAdaptation;

  /** correction of the outside sensor; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model OutsideSensorCorrection is Wolf.HcOutsideSensorCorrection;

  /** how the speed of the heating-circuit pump is set; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model PumpSpeedVariant is Wolf.HcPumpSpeedVariant;

  /** mixer motor opening; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model MixerOpening is Wolf.HcMixerOpening;

  /** mixer motor closing; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model MixerClosing is Wolf.HcMixerClosing;

  /** speed of the mixer-circuit pump (PWM signal), in %; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model MixerPumpPWM is Wolf.HcMixerPumpPWM;

  /** state of the hot-water charging pump at the module; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model ChargingPump is Wolf.HcChargingPump;

  /** state of the circulation pump at the module; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model CirculationPump is Wolf.HcCirculationPump;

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
    value: temp10;
  }

  /** setback room temperature setpoint */
  @wcrc(0x08, 0x00)
  @inherit(crcr, crcw)
  @Ebus.example("value 21.5", "50 22 58 08 00", "d7 00")
  model RoomSetbackTemp {
    // 10.0 to 21.5: no range here, a bound of an integer type cannot be fractional
    value: temp10;
  }

  /** room temperature setpoint of the frost protection */
  @wcrc(0x14, 0x0a)
  @inherit(crcr, crcw)
  @Ebus.example("value 10.0", "50 22 96 14 0a", "64 00")
  model RoomFrostProtectionTemp {
    @minValue(4)
    @maxValue(16)
    @step(0.5)
    value: temp10;
  }

  /** steepness of the heating curve */
  @wcrc(0x0e, 0x01)
  @inherit(crcr, crcw)
  @Ebus.example("value 10.0", "50 22 cd 0e 01", "64 00")
  model GradientCurve {
    // 2.5 to 40.0: no range here, for the same reason
    @divisor(10)
    value: UIN;
  }

  /** outside temperature of the summer / winter changeover */
  @wcrc(0x16, 0x01)
  @inherit(crcr, crcw)
  @Ebus.example("value 20.0", "50 22 25 16 01", "c8 00")
  model SummerWinterChangeOverTemp {
    @minValue(8)
    @maxValue(30)
    @step(0.5)
    value: temp10;
  }

  /** maximum flow temperature */
  @wcrc(0x28, 0x00)
  @inherit(crcr, crcwi)
  @Ebus.example("value 75.0", "50 22 64 28 00", "ee 02")
  model SupplyMaxTemp {
    @minValue(8)
    @maxValue(82)
    @step(0.5)
    value: temp10;
  }

  /** minimum flow temperature */
  @wcrc(0x2b, 0x01)
  @inherit(crcr, crcwi)
  @Ebus.example("value 8.0", "50 22 81 2b 01", "50 00")
  model SupplyMinTemp {
    @minValue(8)
    @maxValue(82)
    @step(0.5)
    value: temp10;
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
