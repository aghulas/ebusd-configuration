import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";

using Ebus;
using Ebus.Num;
using Ebus.Str;

namespace Wolf;

// Reads addressed to a gas boiler automat of the WTC-A series (WTC 15-A to 45-A) that answers
// the scan with identification W and software 1200 (ZZ 0x08 from the file name). SW1200 in the
// file name makes ebusd load this file for that software only, in place of the controller file
// 08..hc, which is not meant for this boiler. Established on one WTC 45-A, a single boiler
// without system manager (third-party data: a passive capture and three memory dumps around
// changes made on the panel). Read only. Evidence: wtc45a-third-party-data.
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
  model Status is Wolf.GasAStatus;

  // --- Heating-specialist parameters in EEPROM (50 00, area 2), read only ---
  // The parameter block of the automat runs from EEPROM 0x17 to 0x3b, with its check byte at
  // 0x3c (the rule of the WTC-GB block). A byte is a field when it changed with one parameter
  // changed on the panel of the WTC 45-A, by one step, between two memory dumps. The ID reads
  // the ten bytes 0x17 to 0x20; its check byte is that of the Weishaupt routine, but a request
  // of this ID to software 1200 has not been seen (the dumps were read eight bytes at a time).
  // Left out: 0x19, which changed with P34 in its low four bits (5 to 15 min) under an
  // unchanged high nibble, a field ebusd types cannot carry; 0x1e, which changed from 0xff to
  // 0xfc with P37 from 100 to 99 %, a scale not settled by one step; the other bytes, which no
  // change moved.

  /** heating-specialist parameters P31, P32, P41 and P42, EEPROM 0x17 to 0x20 */
  @inherit(memr)
  @ext(0xef, 0x92, 0x17)
  model InstallerParameters {
    /** maximum flow temperature (parameter P31) */
    SupplyMaxTemp: temp0;

    /** flow switching difference (parameter P32) */
    @unit("K")
    SupplySwitchDiff: UCH;

    @maxLength(6)
    ign1: IGN;

    /** pump run-on time after heating operation (parameter P41) */
    @unit("min")
    PumpRunOnHeating: BI0_6;

    /** minimum pump rating (parameter P42) */
    PumpLoadMin: percent0;
  }
}
