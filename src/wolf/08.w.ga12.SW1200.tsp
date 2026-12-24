import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";
import "./hypotheses_inc.tsp";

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
  @Ebus.example(
    "gas WTC 45-A, single boiler: burner on minimum load, no flue gas sensor, no tank",
    "50 0a 01 06 7f 42 1a 4c ff ff 00 09 de 0a 1f"
  )
  @Ebus.example(
    "burner off, the pump in continuous run",
    "50 0a 01 00 47 02 1d 48 ff ff 00 09 de 0a 1f"
  )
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

  // Twelve bytes from 0x19, placed by the vendor tool's table for this software (0012366), whose
  // byte for every parameter changed in the dumps is the byte that moved (P31, P32, P34, P37, P41,
  // P42) and whose check byte 0x3c is the one the dumps hold. Per field:
  // - P34 (low nibble of 0x19) changed with the panel in the dumps, 5 to 15 min.
  // - P11 (bits 4 and 5 of 0x19, the list index plus one) and P43 (0x21): offset from the vendor
  //   table only, not yet seen to change on a bus; one value each in the dumps (2, natural gas;
  //   90 %), not compared with the panel.
  // P36 (0x1c), P37 (0x1e) and P38 (0x24) are read by InstallerParameters3. The request shape
  // (code b2) is answered by automats 03.06 and 03.15; a request of this ID to software 1200 has
  // not been seen.

  /** heating-specialist parameters P34, P11 and P43, EEPROM 0x19 to 0x24 */
  @inherit(memr)
  @ext(0xdd, 0xb2, 0x19)
  model InstallerParameters2 {
    /** burner short-cycle lock (parameter P34) */
    @unit("min")
    BurnerBlockingTime: BI0_4;

    /** gas type (parameter P11) */
    @values(_gasType)
    GasType: BI4_2;

    @maxLength(7)
    ign1: IGN;

    /** maximum pump rating (parameter P43) */
    PumpLoadMax: percent0;

    @maxLength(3)
    ign2: IGN;
  }

  // Nine bytes from 0x1c, placed by the vendor tool's table for this software (0012366), with its
  // scale: the raw byte times 0.390625 plus 0.39, in %. ebusd has no integer divisor for that
  // scale, so the three fields take the value list _ratingPercent, which names the raw values the
  // panel sets by their whole percent (percent x 2.55 rounded down: 252 = 99, 255 = 100) and the
  // others by the vendor formula (253 = 99.2). U1L, since 0xff is a value here (100 %). Per field:
  // - P37 (0x1e) changed with the panel in the dumps, 0xff to 0xfc with 100 to 99 %.
  // - P36 (0x1c) and P38 (0x24): offset and scale from the vendor table only, not yet seen to
  //   change on a bus; one value each in the dumps, not compared with the panel.
  // The request (code 82, nine bytes of area 2) has not been seen answered by software 1200.

  /** heating-specialist parameters P36, P37 and P38, EEPROM 0x1c to 0x24 */
  @inherit(memr)
  @ext(0x54, 0x82, 0x1c)
  model InstallerParameters3 {
    /** minimum boiler rating (parameter P36) */
    @values(_ratingPercent)
    @unit("%")
    LoadMin: U1L;

    @maxLength(1)
    ign1: IGN;

    /** maximum rating in heating operation (parameter P37) */
    @values(_ratingPercent)
    @unit("%")
    LoadMaxHeating: U1L;

    @maxLength(5)
    ign2: IGN;

    /** maximum rating in hot-water operation (parameter P38) */
    @values(_ratingPercent)
    @unit("%")
    LoadMaxDHW: U1L;
  }

  // --- RAM reads whose meaning comes from the vendor service tool's symbol file alone. One
  // owner of a WTC 15-A reports that they answer; no bytes are on record and no value was
  // compared with the panel. Hypotheses at the user level NOT_YET_CONFIRMED, records of the
  // workbench ---

  /** standby flag of the boiler automat, RAM 0x20; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatStandby is Wolf.HcGa12AutomatStandby;

  /** demand bits of the boiler automat, RAM 0x21; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatDemandBits is Wolf.HcGa12AutomatDemandBits;

  /** release bits of the boiler automat, RAM 0x22; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatReleaseBits is Wolf.HcGa12AutomatReleaseBits;

  /** inputs of the boiler automat, RAM 0x27; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatInputs is Wolf.HcGa12AutomatInputs;

  /** pump flag of the boiler automat, RAM 0x28; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatPumpFlag is Wolf.HcGa12AutomatPumpFlag;

  /** outputs of the boiler automat, RAM 0x2b; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatOutputs is Wolf.HcGa12AutomatOutputs;

  /** ignition output of the boiler automat, RAM 0x2c; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatIgnition is Wolf.HcGa12AutomatIgnition;

  /** byte of the boiler automat at RAM 0x5b that the vendor tool shows as hydraulic separator sensor B11, raw; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatSeparatorByte is Wolf.HcGa12AutomatSeparatorByte;

  /** outside temperature of the boiler automat, RAM 0x5f; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatOutsideTemp is Wolf.HcGa12AutomatOutsideTemp;

  /** flue gas temperature of the boiler automat, RAM 0x60; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatFlueGasTemp is Wolf.HcGa12AutomatFlueGasTemp;

  /** buffer temperature of the boiler automat, RAM 0x66; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatBufferTemp is Wolf.HcGa12AutomatBufferTemp;

  /** flow temperature of the boiler automat, RAM 0x68; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatSupplyTemp is Wolf.HcGa12AutomatSupplyTemp;
}

// Gas type of a WTC-A automat (parameter P11): bits 4 and 5 of EEPROM 0x19 hold the index of the
// vendor tool's list plus one.
enum _gasType {
  liquefiedGas: 1,
  naturalGas: 2,
  naturalGasFlueDamper: 3,
}
