import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";
import "./hypotheses_inc.tsp";

using Ebus;
using Ebus.Num;

namespace Wolf;

// Exchange between the room controller (QQ 0xf0) and heating module #3 (ZZ 0x52).
namespace em3 {
  // Hypotheses (hypotheses/test-channel.toml of the workbench, h002, h014 to h022): read-only messages
  // whose meaning comes from the vendor service tool's forms, not from a display comparison.
  // Level NOT_YET_CONFIRMED: hidden from a client without that level.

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

  /** state of the module's switched output, manual or automatic, off or on; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model VoltageOutputState is Wolf.HcVoltageOutputState;

  /** outside temperature at the module's sensor input, -100.0 when no sensor is fitted; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model OutsideTemp is Wolf.HcModuleOutsideTemp;

  /** room-controller / heating-module exchange */
  @passive
  @qq(0xf0)
  model HcMode is Wolf.HcMode;

  // Settings of the heating circuit, read and written. The module acknowledges a write from
  // any master. It takes the two flow limits from the address of ebusd as well, the others
  // only from source address 0xff (`write -s ff`).

  /** normal room temperature setpoint */
  @wcrc(0x05, 0x00)
  @inherit(crcr, crcw)
  model RoomNormalTemp {
    @minValue(16)
    @maxValue(35)
    @step(0.5)
    value: temp10;
  }

  /** setback room temperature setpoint */
  @wcrc(0x08, 0x00)
  @inherit(crcr, crcw)
  model RoomSetbackTemp {
    // 10.0 to 21.5: no range here, a bound of an integer type cannot be fractional
    value: temp10;
  }

  /** room temperature setpoint of the frost protection */
  @wcrc(0x14, 0x0a)
  @inherit(crcr, crcw)
  model RoomFrostProtectionTemp {
    @minValue(4)
    @maxValue(16)
    @step(0.5)
    value: temp10;
  }

  /** steepness of the heating curve */
  @wcrc(0x0e, 0x01)
  @inherit(crcr, crcw)
  model GradientCurve {
    // 2.5 to 40.0: no range here, a bound of an integer type cannot be fractional
    @divisor(10)
    value: UIN;
  }

  /** outside temperature of the summer / winter changeover */
  @wcrc(0x16, 0x01)
  @inherit(crcr, crcw)
  model SummerWinterChangeOverTemp {
    @minValue(8)
    @maxValue(30)
    @step(0.5)
    value: temp10;
  }

  /** maximum flow temperature */
  @wcrc(0x28, 0x00)
  @inherit(crcr, crcwi)
  model SupplyMaxTemp {
    @minValue(8)
    @maxValue(82)
    @step(0.5)
    value: temp10;
  }

  /** minimum flow temperature */
  @wcrc(0x2b, 0x01)
  @inherit(crcr, crcwi)
  model SupplyMinTemp {
    @minValue(8)
    @maxValue(82)
    @step(0.5)
    value: temp10;
  }

  // Other values and settings of the heating circuit, read side only: no write of them was
  // captured on this module.

  /** flow setpoint of the heating circuit */
  model SupplyHCSetTemp is Wolf.SupplyHCSetTemp;

  /** flow temperature of the heating circuit */
  model SupplyHCTemp is Wolf.SupplyHCTemp;

  /** boiler boost offset */
  model BoilerMCBoostTemp is Wolf.BoilerMCBoostTemp;

  /** mixer parameter */
  model MixerParameter is Wolf.MixerParameter;

  /** state of the mixer-circuit pump */
  model MixerPump is Wolf.MixerPump;

  /** state of the H1 digital input: on while its contact is closed */
  model H1Status is Wolf.H1Status;

  /** operating mode */
  model OperatingMode is Wolf.OperatingMode;

  /** circulation return temperature setpoint */
  model CirculationReturnSetTemp is Wolf.CirculationReturnSetTemp;

  /** software version, major part */
  model VersionMajor is Wolf.UnitVersionMajor;

  /** software version, minor part */
  model VersionMinor is Wolf.UnitVersionMinor;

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
