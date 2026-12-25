import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";
import "./ga315_inc.tsp";

using Ebus;
using Ebus.Num;

namespace Wolf;

// Boiler 1 (ZZ 0x08 from the file name): a gas boiler automat of the WTC-A series, software 0315 and hardware 0301. The reads are in Ga315_inc.
namespace ga315 {
  // --- Status broadcast (50 0A to 0xfe from 0xf1), passive ---
  // Conditional on purpose: the condition holds wherever this file is loaded (it is selected by
  // that scan answer), and a conditional message is not refused by ebusd next to another
  // conditional one with the same key. ka/Status of the broadcast file has this key, and takes
  // the telegram while a system manager (Kromschroeder at 15) answers the scan; without the
  // condition ebusd would refuse this message where it loads the file of 15 first, and stop
  // reading this file at it. Evidence: status-broadcast-owner.
  // As in 08.w.ga12.SW1200: this message takes the telegram of KaStatus where this file is
  // loaded.
  /** status the gas boiler broadcasts every 30 s */
  @passive
  @zz(BROADCAST)
  @qq(0xf1)
  @ext(0x50, 0x0a)
  @conditionExt(Id.Id.mf, 0x08, "80")
  @Ebus.example(
    "gas WTC 25-A, single boiler, burner on",
    "50 0a 01 06 7f 52 22 52 ff ff 00 03 02 03 2d"
  )
  @Ebus.example(
    "phase 19, burner starting: a phase no manual names, ebusd prints the number",
    "50 0a 01 13 47 12 51 4a ff ff 00 03 02 03 2d"
  )
  model Status is Wolf.GasAStatus;

  // Heat demand, passive: sent by the cascade manager (QQ 0x10, the master address of the system manager)
  // to the master address of this boiler. A boiler that stands alone receives none: the message is
  // available only where address 15 answered the scan as Kromschroeder. No telegram to this automat is
  // on record (evidence: mixed-cascades).

  /** heat demand of the cascade manager to the first boiler */
  @passive
  @qq(0x10)
  @zz(0x03)
  @conditionExt(Id.Id.mf, 0x15, "80")
  model PowerDemand is Wolf.PowerDemand;

  union _includes {
    Ga315_inc,
  }
}
