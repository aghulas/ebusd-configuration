import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";
import "./ga315_inc.tsp";

using Ebus;
using Ebus.Num;

namespace Wolf;

// Boiler D (P12) of a cascade, master 0x73, slave 0x78: a gas boiler automat of the WTC-A series, software 0315 and hardware 0301. Read only.
// The reads are those of the same automat at 08, whose requests carry a check byte over the register or
// memory address alone; no automat of this software was read at this address. The status broadcast from
// 0xf1 is left out: in a cascade it is the manager's. Evidence: mixed-cascades.
namespace ga315_4 {
  // Passive: sent by the cascade manager (QQ 0x10, the master address of the system manager).

  /** heat demand of the cascade manager to the fourth boiler */
  @passive
  @qq(0x10)
  @zz(0x73)
  model PowerDemand is Wolf.PowerDemand;

  union _includes {
    Ga315_inc,
    Ga315_user_inc,
    Ga315_sensors_inc,
  }
}
