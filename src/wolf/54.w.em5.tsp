import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";

using Ebus;
using Ebus.Num;

namespace Wolf;

// Exchange between the room controller (QQ 0x37) and heating module #5 (ZZ 0x54).
// Module address 5 (switch position 5, circuit 5): slave 0x54; its room unit #5 sends from
// master 0x37. Both from the vendor's address tables (evidence: larger-cascades).
namespace em5 {
  /** room-controller / heating-module exchange */
  @passive
  @qq(0x37)
  model HcMode is Wolf.HcMode;

  // Settings of the heating circuit, read only: the registers and codecs of modules #2 and
  // #3, where they are read and written; no write was seen on this module number.

  /** normal room temperature setpoint */
  model RoomNormalTemp is Wolf.RoomNormalTemp;

  /** setback room temperature setpoint */
  model RoomSetbackTemp is Wolf.RoomSetbackTemp;

  /** room temperature setpoint of the frost protection */
  model RoomFrostProtectionTemp is Wolf.RoomFrostProtectionTemp;

  /** steepness of the heating curve */
  model GradientCurve is Wolf.GradientCurve;

  /** outside temperature of the summer / winter changeover; -40.0 = off */
  model SummerWinterChangeOverTemp is Wolf.SummerWinterChangeOverTemp;

  /** maximum flow temperature */
  model SupplyMaxTemp is Wolf.SupplyMaxTemp;

  /** minimum flow temperature */
  model SupplyMinTemp is Wolf.SupplyMinTemp;

  // Other values of the heating circuit, read side only.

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
}
