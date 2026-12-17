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
// and values), pp. 55 to 58. Read only. Evidence: sol-identification.
namespace sol {
  /** temperature */
  @unit("°C")
  @divisor(10)
  scalar soltemp extends SIN;

  /** default *r */
  @base(0x09, 0x00)
  model r {}

  /** buffer tank temperature, top (sensor TPO) */
  @inherit(r)
  @ext(0x8a, 0xf4, 0x02)
  model BufferTopTemp {
    value: soltemp;
  }

  /** buffer tank temperature, bottom (sensor TPU) */
  @inherit(r)
  @ext(0x8e, 0xf4, 0x02)
  model BufferBottomTemp {
    value: soltemp;
  }

  /** collector temperature (sensor TKO) */
  @inherit(r)
  @ext(0x28, 0xf5, 0x02)
  model CollectorTemp {
    value: soltemp;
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
