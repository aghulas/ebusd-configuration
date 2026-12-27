import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";
import "./hypotheses_inc.tsp";
import "./room_inc.tsp";

using Ebus;
using Ebus.Num;

namespace Wolf;

@zz(0xf5) // room unit of heating circuit #3 (FS)
namespace fs3 {
  /** parts shared by the room units */
  union _includes {
    Room_circuit_inc,
    Room_changeover_inc,
    Room_level_inc,
    Room_read_inc,
    Room_inc,
    Room_plain_inc,
    Room_own_inc,
    Room_write_inc,
    Room_own_write_inc,
    Room_setting_write_inc,
    Room_loading_write_inc,
  }

  // Heat demand, passive: sent by this room unit (QQ 0xf0, its master address) to master
  // 0xf1, whose slave address has no file of its own. 0xf1 is the cascade manager on the
  // installation this was established on; a single boiler without one is reported to have
  // the same master.

  /** heat demand of the room unit, sent to master 0xf1 (the cascade manager where one is fitted) */
  @passive
  @qq(0xf0)
  @zz(0xf1)
  @Ebus.example(
    "status 187, heatdemandtemp 25.9, modulation -, dhwsettemp -",
    "05 07 bb ff 9e 01 00 80 ff ff ff"
  )
  model PowerDemand is Wolf.PowerDemand;
}
