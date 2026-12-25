import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";
import "./hypotheses_inc.tsp";
import "./room_inc.tsp";

using Ebus;
using Ebus.Num;

namespace Wolf;

// Heating circuit 4 at the address of its room unit (master 0x17, slave 0x1c), read only: no write was
// tested here. Where the circuit has no room unit, its heating module (0x53) answers here for it: on
// the one installation read, 0x1c identifies as a module (software 7203). Two parts are read whatever
// answers; the parts of a room unit only where the scan finds no software of a module (23xx, 32xx, 67xx, 72xx),
// the rule of the files of circuits 4 to 8. 23xx and 67xx are a precaution: neither was seen at the address of a
// room unit, and no room unit on record has them. A module announces itself with the master address of its room
// unit, and ebusd may take that for the answer of this address: a room unit would then lack its reads.
// So the files of circuits 1 to 3, which hold writes, have no such rule. No room unit was read
// at this address: its registers are those of circuits 1 to 3, which do not depend on the bus address. Evidence:
// wtc60-sw1200-third-party-log, larger-cascades, room-unit-or-module.
@zz(0x1c)
namespace fs4 {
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

  // Heat demand, passive: sent from master 0x17 to master 0xf1, as the room units do.

  /** heat demand of heating circuit 4, sent to master 0xf1 (the cascade manager where one is fitted) */
  @passive
  @qq(0x17)
  @zz(0xf1)
  @Ebus.example(
    "status 187, heatdemandtemp 39.0, modulation -, dhwsettemp -",
    "05 07 bb ff 70 02 00 80 ff ff ff"
  )
  model PowerDemand is Wolf.PowerDemand;

  /** reduction of the room setpoint while there is a solar yield, 0.0 = off */
  @Ebus.example("value 0.0", "50 22 ac 81 00", "00 00")
  model SolarSetpointReduction is Wolf.SolarSetpointReduction;
}
