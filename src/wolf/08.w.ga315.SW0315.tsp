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

  // Second paths to three values the Status broadcast carries, each equal to the panel of one WTC 25-A
  // (evidence: wtc25a-sw0315-live-values): the RAM of the automat, in whole degrees, read when a client asks,
  // where Status comes every 30 s. The panel gave the flow twice, 66 and 44 °C, the two others once.
  // Values below 0 °C and the value without a sensor were not seen. That the flow of Status comes from the
  // same sensor is not proven: at ten new broadcasts the two were within 1 °C.

  /** outside temperature of the boiler automat, RAM 0x5f; Status OutsideTemp */
  @auth("service")
  @inherit(memr)
  @ext(0x03, 0x01, 0x5f)
  @Ebus.example("panel I33 9 °C", "50 00 03 01 5f", "00 09")
  model AutomatOutsideTemp {
    /** outside temperature, sensor B1 */
    OutsideTemp: temp0s;
  }

  /** flow temperature of the boiler automat, RAM 0x68; Status SupplyTemp */
  @auth("service")
  @inherit(memr)
  @ext(0x34, 0x01, 0x68)
  @Ebus.example("panel I30 66 °C, burner off", "50 00 34 01 68", "00 42")
  @Ebus.example(
    "panel I30 44 °C, burner in operation",
    "50 00 34 01 68",
    "00 2c"
  )
  model AutomatSupplyTemp {
    /** flow temperature of the eSTB sensor */
    SupplyTemp: temp0s;
  }

  /** hot-water temperature of the boiler automat, RAM 0x6a; Status DHWTemp */
  @auth("service")
  @inherit(memr)
  @ext(0x36, 0x01, 0x6a)
  @Ebus.example("panel I34 64 °C", "50 00 36 01 6a", "00 40")
  model AutomatDHWTemp {
    /** hot-water temperature */
    DHWTemp: temp0s;
  }

  // 32 in burner runs, and I11 32 on the panel during one of them, at a time not recorded; never read at the same moment
  // as Status (evidence: wtc25a-sw0315-pump-and-load). The default page of the request is XRAM 0xff.
  /** burner load of the boiler automat, XRAM 0xff07; Status Load */
  @auth("service")
  @inherit(memr)
  @ext(0xe3, 0x03, 0x07)
  @Ebus.example("burner off", "50 00 e3 03 07", "00 00")
  @Ebus.example("panel I11 32, burner in operation", "50 00 e3 03 07", "00 20")
  model AutomatLoad {
    /** burner load */
    @unit("%")
    Load: UCH;
  }

  // Shown and written by the vendor tool; the flow setpoints and the summer/winter flag are not in it, since the tool was
  // not seen sending them. Evidence: wtc-a-user-settings-simulated-2026-12-26.
  /** end-user settings of the boiler automat, EEPROM 0x3d to 0x43 */
  model UserSettings is Wolf.Ga315UserSettings;

  union _includes {
    Ga315_inc,
  }
}
