import "@ebusd/ebus-typespec";
import "./_templates.tsp";

using Ebus;
using Ebus.Num;

namespace Tem;

// Weishaupt WRSol 2.0 solar controller, display version 2.51: slave 0x15, identified as
// manufacturer TEM with software 2522 and hardware 1112. Its device ID differs between units
// (19146 and 17929 for the same software and hardware), so this file is selected by the software
// version and carries no ID in its name. No identification read here: ebusd adds its own for a
// scanned address, and a second one of that key makes it refuse the file.
// Values are read from the controller's RAM with service 09 00 (two bytes, low byte first); the
// same addresses give zeros with 09 02. Established on one WRSol 2.0 at 0x15, without a system
// manager, each value read next to the controller's display (third-party data); names and
// meanings from the controller's manual 83258305, section 6.2 (reading of temperatures
// and values), pp. 55 to 58, and for the pump speed the display's PS (solar pump, p. 9) and the
// vendor's RAM map (Drehzahl_K1, in tenths of a percent). The tank pair is the storage tank's
// TSO / TSU: the vendor's RAM map, the manual's sensor table for hydraulic variant 54 (p. 10, no
// buffer sensor) and the controller's display agree; named BufferTopTemp / BufferBottomTemp up
// to 3.6.x. Circuit wrsol from 3.7.0 (sol up to 3.6.x, a name that did not say which solar
// device: a Kromschröder WCM-SOL module answers at 0x15 too). Read only.
// Evidence: sol-identification.
namespace wrsol {
  /** temperature */
  @unit("°C")
  @divisor(10)
  scalar soltemp extends SIN;

  /** default *r */
  @base(0x09, 0x00)
  model r {}

  /** storage tank temperature, top (sensor TSO; on hydraulic variant 54 the WES energy store) */
  @inherit(r)
  @ext(0x8a, 0xf4, 0x02)
  model StorageTopTemp {
    value: soltemp;
  }

  /** storage tank temperature, bottom (sensor TSU; on hydraulic variant 54 the WES energy store) */
  @inherit(r)
  @ext(0x8e, 0xf4, 0x02)
  model StorageBottomTemp {
    value: soltemp;
  }

  /** collector temperature (sensor TKO) */
  @inherit(r)
  @ext(0x28, 0xf5, 0x02)
  model CollectorTemp {
    value: soltemp;
  }

  /** speed of the solar pump PS */
  @inherit(r)
  @ext(0x3c, 0xf5, 0x02)
  model CollectorPumpSpeed {
    @unit("%")
    @divisor(10)
    value: UIN;
  }

  /** average speed of the solar pump PS */
  // The vendor's MittlDrehz_1 (0xf532 at v2.40) at the +0x0c shift: 287, 298, 317 and 325 read
  // beside a displayed average of 29, 30, 32 and 33 %, tenths of a percent (third-party data,
  // 2026-12-19). From 3.9.0.
  @inherit(r)
  @ext(0x3e, 0xf5, 0x02)
  model CollectorPumpAverageSpeed {
    @unit("%")
    @divisor(10)
    @minValue(0)
    @maxValue(100)
    value: UIN;
  }

  /** collector power */
  // The vendor's SolarLeistung1 (0xf536 at v2.40) at the +0x0c shift: 9, 8 and 7 read beside a
  // displayed collector power of 0.9, 0.8 and 0.7 kW, tenths of a kW (third-party data,
  // 2026-12-19). From 3.9.0.
  @inherit(r)
  @ext(0x42, 0xf5, 0x02)
  model CollectorPower {
    @unit("kW")
    @divisor(10)
    value: UIN;
  }

  /** collector yield since the last reset of the partial counter */
  @inherit(r)
  @ext(0x46, 0xf5, 0x02)
  model YieldPartial {
    @unit("kWh")
    value: UIN;
  }

  /** collector yield since commissioning, cannot be reset */
  @inherit(r)
  @ext(0x4a, 0xf5, 0x02)
  model YieldTotal {
    @unit("MWh")
    @divisor(10)
    value: UIN;
  }

  // The vendor's GewinnTotLow1 (0xf53c at v2.40), between two words read beside the display at the
  // same +0x0c shift. Answered 25 with YieldTotal at 107.7 MWh: not the total modulo 10 MWh, perhaps
  // the kWh above its last 0.1 MWh. Not seen counting (h660 of the workbench).
  /** total collector yield, low part; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @inherit(r)
  @ext(0x48, 0xf5, 0x02)
  model YieldTotalLow {
    /** total collector yield, low part */
    @unit("kWh")
    value: UIN;
  }

  /** operating hours of the solar pump since commissioning, cannot be reset */
  @inherit(r)
  @ext(0x4c, 0xf5, 0x02)
  model CollectorPumpHours {
    @unit("h")
    value: UIN;
  }

  /** highest collector temperature since the last reset: at midnight when the clock is set, by Reset, at power-on */
  @inherit(r)
  @ext(0x96, 0xf5, 0x02)
  model CollectorMaxTemp {
    value: soltemp;
  }
}
