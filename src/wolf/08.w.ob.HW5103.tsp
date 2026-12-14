import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";

using Ebus;
using Ebus.Num;

namespace Wolf;

// Register reads addressed to an oil boiler automat WTC-OB (ZZ 0x08 from the file name).
// Established on one WTC-OB 35-B that answers the scan with identification W, software 0520 and
// hardware 5103, a single boiler without system manager. HW5103 in the file name makes ebusd load
// this file for that hardware only: the WTC-GB automats (hardware 0501) keep 08.w.bc1.SW1104,
// and an automat with another hardware keeps what it got before. Only the registers a bus read
// on that boiler backs are here. The status this boiler broadcasts (50 0A to 0xfe) matches
// KaStatus of the broadcast file by its ID; no telegram of it was decoded with these definitions.
// Evidence: wtc-ob-third-party-reads.
namespace ob {
  /** flow temperature (info value i30) */
  model SupplyTemp is Wolf.SupplyTemp;

  /** return temperature (info value i36) */
  model ReturnTemp is Wolf.ReturnTemp;
}
