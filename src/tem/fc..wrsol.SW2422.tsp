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
// (RAM map for internal version 2.40). The shared values follow the SW2522 layout with
// address shifts. The scale of CollectorPower was found on a unit with software 2422, against its yield
// counters. ErrorBits answered only zero there: a hypothesis (h443 of the workbench), hidden from
// a client without the level NOT_YET_CONFIRMED. No value was compared with the display of a unit
// with software 2422.
// The shared names expose one circuit on either version. The namespace has its own name
// because TypeSpec merges namespaces of one name. Read only. Evidence: sol-identification.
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
  @inherit(r)
  @ext(0x32, 0xf5, 0x02)
  model CollectorPumpAverageSpeed {
    @unit("%")
    @divisor(10)
    @minValue(0)
    @maxValue(100)
    value: UIN;
  }

  /** collector power */
  // SolarLeistung1. Tenths of a kW, as on the WRSol 2.0 (the vendor's map says kW): the power
  // added up over two periods gives the increase of both yield counters (third-party data,
  // 2026-12-24). A few raw values of 65508 and above, with the pump stopped, are not explained.
  @inherit(r)
  @ext(0x36, 0xf5, 0x02)
  model CollectorPower {
    @unit("kW")
    @divisor(10)
    value: UIN;
  }

  // Read as zero only, no fault seen: which bit is which fault is open.
  /** solar controller error bits; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @inherit(r)
  @ext(0x30, 0xf4, 0x02)
  model ErrorBits {
    /** solar controller error bits */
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

  // The vendor's GewinnTotLow1, 0 to 9999 kWh in its map. The same value as on software 2522, where
  // it answered 25 (h660 of the workbench); no answer of a 2422 has been compared with a display.
  /** total collector yield, low part; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @inherit(r)
  @ext(0x3c, 0xf5, 0x02)
  model YieldTotalLow {
    /** total collector yield, low part */
    @unit("kWh")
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
