import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";
import "./ga12_inc.tsp";

using Ebus;
using Ebus.Num;

namespace Wolf;

// Boiler 1 (ZZ 0x08 from the file name): a gas boiler automat of the WTC-A series, software 1200. The reads are in Ga12_inc.
namespace ga12 {
  // --- Status broadcast (50 0A to 0xfe from 0xf1), passive ---
  // Conditional on purpose: the condition holds wherever this file is loaded (it is selected by
  // that scan answer), and a conditional message is not refused by ebusd next to another
  // conditional one with the same key. ka/Status of the broadcast file has this key, and takes
  // the telegram while a system manager (Kromschroeder at 15) answers the scan; without the
  // condition ebusd would refuse this message where it loads the file of 15 first, and stop
  // reading this file at it. Evidence: status-broadcast-owner.
  // The telegram KaStatus of the broadcast file decodes, with the meaning of the bytes on this
  // boiler. ebusd takes a passive message with a fixed source before one without, and this file
  // is loaded for software 1200 only: there this message gets the telegram, elsewhere KaStatus
  // keeps it. On the WTC 45-A the storage tank and hot-water bytes read 0xff in every telegram
  // (no tank sensor at the boiler).
  /** status the gas boiler broadcasts every 30 s */
  @passive
  @zz(BROADCAST)
  @qq(0xf1)
  @ext(0x50, 0x0a)
  @conditionExt(Id.Id.mf, 0x08, "80")
  @Ebus.example(
    "gas WTC 45-A, single boiler: burner on minimum load, no flue gas sensor, no tank",
    "50 0a 01 06 7f 42 1a 4c ff ff 00 09 de 0a 1f"
  )
  @Ebus.example(
    "burner off, the pump in continuous run",
    "50 0a 01 00 47 02 1d 48 ff ff 00 09 de 0a 1f"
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

  // Second paths to two values the Status broadcast carries: the RAM of the automat, in whole degrees, read when a client asks, where
  // Status comes every 30 s. On one WTC 15-A the outside temperature was the same in 210 passes of 210 (3 to 8 °C), the flow within
  // 1 °C in 181 of 208 and within 5 in all, read some ten seconds after the broadcast. Values below 0 °C and the value without a
  // sensor were not seen. Evidence: wtc15a-sw1200-raw-states-2026-12-29.

  /** outside temperature of the boiler automat, RAM 0x5f; Status OutsideTemp */
  @auth("service")
  @inherit(memr)
  @ext(0x03, 0x01, 0x5f)
  @Ebus.example("8 °C in Status", "50 00 03 01 5f", "00 08")
  model AutomatOutsideTemp {
    /** outside temperature, sensor B1 */
    OutsideTemp: temp0s;
  }

  /** flow temperature of the boiler automat, RAM 0x68; Status SupplyTemp */
  @auth("service")
  @inherit(memr)
  @ext(0x34, 0x01, 0x68)
  @Ebus.example("heating, 33 °C in Status", "50 00 34 01 68", "00 22")
  model AutomatSupplyTemp {
    /** flow temperature of the eSTB sensor */
    SupplyTemp: temp0s;
  }

  // Shown and written by the vendor tool; the hot-water setpoint and the summer/winter flag are not in it, since the tool
  // was not seen sending them. Evidence: wtc-a-user-settings-simulated-2026-12-26.
  /** end-user settings of the boiler automat, EEPROM 0x3d to 0x43 */
  model UserSettings is Wolf.Ga12UserSettings;

  union _includes {
    Ga12_inc,
  }
}
