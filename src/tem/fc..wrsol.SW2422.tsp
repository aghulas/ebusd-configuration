import "@ebusd/ebus-typespec";
import "./_templates.tsp";

using Ebus;
using Ebus.Num;

namespace Tem;

// Weishaupt WRSol solar controller, internal version 2.40: master 0xf7, slave 0xfc, identified as
// manufacturer TEM, ID WRSol, software 2422 and hardware 1112 (two units on record). Selected by
// the software version; no identification read here, for the reason given in 15..wrsol.SW2522.
// Values are read from the controller's RAM with service 09 00 (two bytes, low byte first).
// From the vendor document "Implementierte eBUS-Befehle der Weishaupt-Geräte", chapter 11
// (RAM map for internal version 2.40), not read on a unit with software 2422 yet: each address
// is the one of a value of 15..wrsol.SW2522 read next to the display of a WRSol 2.0 (software 2522),
// at the constant shift between the two maps (0x0c in the 0xf5xx range, 6 for the tank pair).
// Circuit wrsol, as 15..wrsol.SW2522: the message names and comments are the same (CollectorPower
// apart, defined on the 2.0 only), so a client
// sees one solar controller whichever file the scan loads. The namespace has its own name because
// TypeSpec merges namespaces of one name. Read only. Evidence: sol-identification.
namespace wrsol_SW2422 {
  /** temperature */
  @unit("°C")
  @divisor(10)
  scalar soltemp extends SIN;

  /** default *r */
  @base(0x09, 0x00)
  model r {}

  /** storage tank temperature, top (sensor TSO; on hydraulic variant 54 the WES energy store) */
  @inherit(r)
  @ext(0x84, 0xf4, 0x02)
  model StorageTopTemp {
    value: soltemp;
  }

  /** storage tank temperature, bottom (sensor TSU; on hydraulic variant 54 the WES energy store) */
  @inherit(r)
  @ext(0x88, 0xf4, 0x02)
  model StorageBottomTemp {
    value: soltemp;
  }

  /** collector temperature (sensor TKO) */
  @inherit(r)
  @ext(0x1c, 0xf5, 0x02)
  model CollectorTemp {
    value: soltemp;
  }

  /** speed of the solar pump PS */
  @inherit(r)
  @ext(0x30, 0xf5, 0x02)
  model CollectorPumpSpeed {
    @unit("%")
    @divisor(10)
    value: UIN;
  }

  /** average speed of the solar pump PS */
  // MittlDrehz_1 of the vendor's map, tenths of a percent as on the WRSol 2.0 (from 3.9.0). The
  // collector power (SolarLeistung1, 0xf536) is not defined here: the vendor's map gives it in kW,
  // the WRSol 2.0 in tenths of a kW, and no 2.40 has been read.
  @inherit(r)
  @ext(0x32, 0xf5, 0x02)
  model CollectorPumpAverageSpeed {
    @unit("%")
    @divisor(10)
    @minValue(0)
    @maxValue(100)
    value: UIN;
  }

  /** collector yield since the last reset of the partial counter */
  @inherit(r)
  @ext(0x3a, 0xf5, 0x02)
  model YieldPartial {
    @unit("kWh")
    value: UIN;
  }

  /** collector yield since commissioning, cannot be reset */
  @inherit(r)
  @ext(0x3e, 0xf5, 0x02)
  model YieldTotal {
    @unit("MWh")
    @divisor(10)
    value: UIN;
  }

  /** operating hours of the solar pump since commissioning, cannot be reset */
  @inherit(r)
  @ext(0x40, 0xf5, 0x02)
  model CollectorPumpHours {
    @unit("h")
    value: UIN;
  }

  /** highest collector temperature since the last reset: at midnight when the clock is set, by Reset, at power-on */
  @inherit(r)
  @ext(0x8a, 0xf5, 0x02)
  model CollectorMaxTemp {
    value: soltemp;
  }
}
