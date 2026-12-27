import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";
import "./bc_inc.tsp";

using Ebus;
using Ebus.Num;

namespace Wolf;

// Register and memory reads addressed to the fourth boiler (ZZ 0x78 from the file name).
// Established on automats that answer the scan with software 1104 (WTC-GB, WCM-CPU): their
// register set (50 22) and their memory layout (50 00, symbol table WH11928). An automat
// with software 0315 (WTC 25-A) answers the same memory requests with other contents, and
// the registers of other software are not established: SW1104 in the file name makes ebusd
// load this file for that software only. The circuit name stays the part before it.
// Boiler address D (P12) of a cascade: master 0x73, slave 0x78, from the vendor's
// address tables; the layout is that of the first two boilers, read at 08 and 18 (evidence:
// larger-cascades).
namespace bc4 {
  // Heat demand, passive: sent by the cascade manager (QQ 0x10, the master address of the
  // system manager) to the master address of this boiler (ZZ 0x73). ebusd loads a file for a
  // scanned slave address only, hence the message is here.

  /** heat demand of the cascade manager to the fourth boiler */
  @passive
  @qq(0x10)
  @zz(0x73)
  model PowerDemand is Wolf.PowerDemand;

  // Second path to the hot-water setpoint of the heat demand, which ebusd receives and cannot ask for.
  /** hot-water setpoint in force of the boiler automat, RAM 0x6f; PowerDemand DHWSetTemp */
  @auth("service")
  model AutomatDHWSetpoint is Wolf.BcAutomatDHWSetpoint;

  union _includes {
    Bc_inc,
  }
}
