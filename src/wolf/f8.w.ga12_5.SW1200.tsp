import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";
import "./ga12_inc.tsp";

using Ebus;
using Ebus.Num;

namespace Wolf;

// Boiler E (P12), master 0xf3, slave 0xf8: a gas boiler automat of the WTC-A series, software 1200. Read only.
// Boiler E stands in a cascade that a gateway or an external controller drives, never under the system
// manager WCM-KA (four places, A to D). Hence no message of the manager here: no heat demand, whose sender and
// layout are not on record without a manager, and no status broadcast. No boiler was read at this address: the
// reads are those of the same automat at its other addresses. Evidence: boiler-e.
namespace ga12_5 {
  union _includes {
    Ga12_inc,
    Ga12_user_inc,
    Ga12_sensors_inc,
  }
}
