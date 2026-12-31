import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";

using Ebus;
using Ebus.Num;

namespace Wolf;

// Device with software 4241 (hardware 5100) at slave 0x15 and at 0xf6, masters 0x10 and 0xf1: a WCM-SOL solar controller, most
// probably. Inferred from its version (a WCM-COM reports a WCM-SOL as software 342, as a room unit 27.xx is 327) and from the registers
// it broadcasts, those of the solar form of the vendor's service tool; the type byte of its scan answer is not on record. It is
// no system manager WCM-KA: the two are never installed together, and share the addresses.
// ebusd reads the ID of both as "w", so without this file it takes 15.w.ka, the system manager's, with its settings and
// their write lines. This one wins by its software condition. It holds only what the one log on record shows: the status the boiler sends to
// this device. No read is defined: no answer of a WCM-SOL to one is on record. Third-party data, read only.
// Evidence: wcm-sol-identification.
@zz(0x15)
namespace wcmsol {
  /** status of the first boiler */
  @passive
  @qq(0x03)
  @zz(0x10)
  @Ebus.example(
    "oil boiler 05.10 with the burner off, outsidetemp -4.0",
    "50 0a 01 00 00 50 00 52 ff 60 00 fc 80 fd 08"
  )
  model Boiler1Status is Wolf.Status;
}
