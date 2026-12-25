import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";
import "./room_inc.tsp";

using Ebus;
using Ebus.Num;

namespace Wolf;

// Heating circuit 7 at the address of its room unit (master 0xf7, slave 0xfc), read only. The master is in the
// vendor's address table, the slave is master plus 5; nothing was read at this address. The parts are those of
// 1c.w.fs4: two are read whatever answers, as a heating module was seen to answer for a room unit it does not have; the
// parts of a room unit only where the scan finds no module (23xx, 67xx, 72xx, or 32xx, the module of a remote control).
// The solar controller WRSol 2.40 answers at 0xfc too: it is of another manufacturer (TEM), so the scan takes
// tem/fc..wrsol.SW2422 for it and this file for a Kromschroeder device only.
// Evidence: room-units-5-to-8.
@zz(0xfc)
namespace fs7 {
  /** parts a heating module answers too */
  union _includes {
    Room_circuit_inc,
    Room_changeover_read_inc,
    Room_level_inc,
  }

  /** parts of a room unit, not read from a module */
  union roomunit {
    @condition(
      Id.Id.sw,
      "<=2299",
      "2400-3199",
      "3300-6699",
      "6800-7199",
      ">7299"
    )
    settings: Room_inc,

    @condition(
      Id.Id.sw,
      "<=2299",
      "2400-3199",
      "3300-6699",
      "6800-7199",
      ">7299"
    )
    unread: Room_unread_inc,

    @condition(
      Id.Id.sw,
      "<=2299",
      "2400-3199",
      "3300-6699",
      "6800-7199",
      ">7299"
    )
    dates: Room_date_inc,

    @condition(
      Id.Id.sw,
      "<=2299",
      "2400-3199",
      "3300-6699",
      "6800-7199",
      ">7299"
    )
    programs: Room_own_inc,
  }

  // Heat demand, passive: sent from the master of the unit to master 0xf1, as the other room units do.

  /** heat demand of heating circuit 7, sent to master 0xf1 (the cascade manager where one is fitted) */
  @passive
  @qq(0xf7)
  @zz(0xf1)
  model PowerDemand is Wolf.PowerDemand;

  /** reduction of the room setpoint while there is a solar yield, 0.0 = off */
  model SolarSetpointReduction is Wolf.SolarSetpointReduction;
}
