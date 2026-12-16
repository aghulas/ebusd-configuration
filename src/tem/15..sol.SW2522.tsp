import "@ebusd/ebus-typespec";
import "./_templates.tsp";

using Ebus;

namespace Tem;

// Weishaupt WRSol 2.0 solar controller, software 2.51: slave 0x15 (master 0x10), identified as
// manufacturer TEM with software 2522 and hardware 1112. Its device ID differs between units
// (19146 and 17929 for the same software and hardware), so this file is selected by the software
// version and carries no ID in its name.
// Registers are not defined yet: the two published lists of its values disagree on the addresses.
namespace sol {
  /** identification of the solar controller */
  model Id is Ebus.Id.Id;
}
