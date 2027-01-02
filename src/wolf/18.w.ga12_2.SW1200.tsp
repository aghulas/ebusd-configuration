import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";
import "./ga12_inc.tsp";

using Ebus;
using Ebus.Num;

namespace Wolf;

// Boiler B (P12) of a cascade, master 0x13, slave 0x18: a gas boiler automat of the WTC-A series, software 1200. Read only.
// The reads are those of the same automat at 08, whose requests carry a check byte over the register or
// memory address alone; no automat of this software was read at this address. The status broadcast from
// 0xf1 is left out: in a cascade it is the manager's. Evidence: mixed-cascades.
namespace ga12_2 {
  // Passive: sent by the cascade manager (QQ 0x10, the master address of the system manager).

  /** heat demand of the cascade manager to the second boiler */
  @passive
  @qq(0x10)
  @zz(0x13)
  model PowerDemand is Wolf.PowerDemand;

  union _includes {
    Ga12_inc,
    Ga12_user_inc,
    Ga12_sensors_inc,
  }
}
