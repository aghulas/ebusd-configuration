import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";
import "./hypotheses_inc.tsp";

using Ebus;
using Ebus.Num;
using Ebus.Str;

namespace Wolf;

// Reads addressed to a gas boiler automat of the WTC-A series that answers the scan with
// identification W, software 0315 and hardware 0301 (ZZ 0x08 from the file name), seen on
// WTC 15-A and WTC 25-A boilers. SW0315 in the file name makes ebusd load this file for that
// software only, in place of the controller file 08..hc, which is not meant for this boiler.
// Established on one WTC 25-A, a single boiler without system manager, and the status broadcast
// of a second one (third-party data). Read only. Evidence: second-installation-ebus2mqtt,
// automat-firmware-tables, wtc25a-sw0315-third-party-reads.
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

  // --- Heating-specialist parameters in EEPROM (50 00, area 2), read only ---
  // The vendor tool's table for this software starts the block at 0x17 and ends it with a check
  // byte at 0x3c, computed as on the WTC-GB; a dump of one WTC 25-A from 0x00 confirms that byte.
  // P31 at 0x17, the first byte of the block. It equalled the display (44 °C) on that boiler,
  // where a room-led control moves P31 several times a day, so it may change between reads.
  // This four-byte request was not sent by the reporter, whose dump does not say how it was read.

  /** heating-specialist parameter P31, EEPROM 0x17 to 0x1a */
  @inherit(memr)
  @ext(0x23, 0x32, 0x17)
  model InstallerParameters0 {
    /** maximum flow temperature (parameter P31) */
    SupplyMaxTemp: temp0;

    @maxLength(3)
    ign1: IGN;
  }

  // Twelve bytes from 0x1b, the request and answer of the same WTC 25-A. The table places P36,
  // A11, P37, P40/P21/P41, P42, P43, P45/P51, P50, P38, P39 and the cascade address in these
  // bytes, and every byte read decodes inside the range of its parameter; only P42 and P43 were
  // compared with the display (60 and 70 %), and P43 followed a change made on the boiler. The
  // other bytes are left out until a value backs them: P41 is read by InstallerParameters4, P36
  // and P37 by InstallerParameters5.

  /** heating-specialist parameters P42 and P43, EEPROM 0x1b to 0x26 */
  @inherit(memr)
  @ext(0xdf, 0xb2, 0x1b)
  @Ebus.example(
    "P42 60 % and P43 70 %, as on the display",
    "50 00 df b2 1b",
    "00 82 51 51 99 83 3c 46 60 14 ff 04 00"
  )
  model InstallerParameters {
    @maxLength(5)
    ign1: IGN;

    /** minimum pump rating (parameter P42) */
    PumpLoadMin: percent0;

    /** maximum pump rating (parameter P43) */
    PumpLoadMax: percent0;

    @maxLength(5)
    ign2: IGN;
  }

  // P41 in the low six bits of 0x1f, in a message of its own so that InstallerParameters keeps
  // its fields. It equalled the display (3 min) on the same WTC 25-A; bits 6 and 7 (P40, P21 by
  // the table) are left out. This one-byte request was not sent by the reporter: the byte is
  // known from the answer to df b2 1b and from the dump.

  /** heating-specialist parameter P41, EEPROM 0x1f */
  @inherit(memr)
  @ext(0xa7, 0x02, 0x1f)
  model InstallerParameters4 {
    /** pump run-on time after heating operation (parameter P41) */
    @unit("min")
    PumpRunOnHeating: BI0_6;
  }

  // P36 at 0x1c and P37 at 0x1e, in a message of its own so that InstallerParameters keeps its
  // fields. Both equalled the display on the same WTC 25-A (0x51 = 32 %, 0x99 = 60 %, the
  // gateway showing 60 too). The table's scale, 0.390625 per step plus 0.39, has no integer
  // divisor in ebusd: the value list _ratingPercent, shared with 08.w.ga12, names each raw value,
  // by its whole percent where the panel sets it (percent x 2.55 rounded down: 81 = 32, 153 = 60).
  // 0x1d (A11 by the table) is left out. This three-byte request was not sent by the reporter:
  // the bytes are known from the answer to df b2 1b and from the dump.

  /** heating-specialist parameters P36 and P37, EEPROM 0x1c to 0x1e */
  @inherit(memr)
  @ext(0x98, 0x22, 0x1c)
  model InstallerParameters5 {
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
  }

  // The next twelve bytes from 0x27 and from 0x33, the requests and answers of the same WTC 25-A.
  // The vendor tool's table predicted P20 at 0x2e and P30 at 0x37; both bytes equalled the
  // display and the slot reads below (-1 K and 41 °C). Each field reads the same parameter as
  // the slot read of the same name; the other bytes are left out until a value backs them.

  /** heating-specialist parameter P20, EEPROM 0x27 to 0x32 */
  @inherit(memr)
  @ext(0xe3, 0xb2, 0x27)
  model InstallerParameters2 {
    @maxLength(7)
    ign1: IGN;

    /** outside sensor correction (parameter P20) */
    OutsideTempCorrection: temp0sk;

    @maxLength(4)
    ign2: IGN;
  }

  /** heating-specialist parameter P30, EEPROM 0x33 to 0x3e */
  @inherit(memr)
  @ext(0xf7, 0xb2, 0x33)
  model InstallerParameters3 {
    @maxLength(4)
    ign1: IGN;

    /** minimum flow temperature (parameter P30) */
    SupplyMinTemp: temp0;

    @maxLength(7)
    ign2: IGN;
  }

  // --- Heating-specialist parameters read through the display slots (50 03), read only ---
  // The request is one data byte, the slot. Each value equalled the boiler display on two
  // WTC 25-A. InstallerParameters2 and InstallerParameters3 above read the same two parameters
  // from EEPROM.

  /** minimum flow temperature (parameter P30) */
  @inherit(slotr)
  @ext(0x1e)
  @Ebus.example("P30 41 °C, as on the display", "50 03 1e", "36 29 17 1f 08 08")
  @Ebus.example("P30 8 °C, as on the panel", "50 03 1e", "36 08 17 1f 08 08")
  model SupplyMinTemp {
    @maxLength(1)
    ign1: IGN;

    value: temp0;

    @maxLength(4)
    ign2: IGN;
  }

  /** outside sensor correction (parameter P20) */
  @inherit(slotr)
  @ext(0x14)
  @Ebus.example("P20 -1 K, as on the display", "50 03 14", "37 ff 11 15 fc fc")
  @Ebus.example("P20 0 K, as on the panel", "50 03 14", "37 00 11 15 fc fc")
  model OutsideTempCorrection {
    @maxLength(1)
    ign1: IGN;

    value: temp0sk;

    @maxLength(4)
    ign2: IGN;
  }

  // --- RAM reads whose meaning comes from the vendor service tool's symbol file alone, never
  // read on any bus: the automat answers 50 00 in the established reads of this file.
  // Hypotheses at the user level NOT_YET_CONFIRMED, records of the workbench ---

  /** standby flag of the boiler automat, RAM 0x20; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatStandby is Wolf.HcGa315AutomatStandby;

  /** demand bits of the boiler automat, RAM 0x21; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatDemandBits is Wolf.HcGa315AutomatDemandBits;

  /** release bits of the boiler automat, RAM 0x22; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatReleaseBits is Wolf.HcGa315AutomatReleaseBits;

  /** inputs of the boiler automat, RAM 0x27; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatInputs is Wolf.HcGa315AutomatInputs;

  /** pump flag of the boiler automat, RAM 0x28; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatPumpFlag is Wolf.HcGa315AutomatPumpFlag;

  /** outputs of the boiler automat, RAM 0x2b; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatOutputs is Wolf.HcGa315AutomatOutputs;

  /** ignition output of the boiler automat, RAM 0x2c; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatIgnition is Wolf.HcGa315AutomatIgnition;

  /** byte of the boiler automat at RAM 0x5b that the vendor tool shows as hydraulic separator sensor B11, raw; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatSeparatorByte is Wolf.HcGa315AutomatSeparatorByte;

  /** outside temperature of the boiler automat, RAM 0x5f; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatOutsideTemp is Wolf.HcGa315AutomatOutsideTemp;

  /** flue gas temperature of the boiler automat, RAM 0x60; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatFlueGasTemp is Wolf.HcGa315AutomatFlueGasTemp;

  /** flow temperature B12 of the boiler automat, RAM 0x64; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatSupplyTempB12 is Wolf.HcGa315AutomatSupplyTempB12;

  /** buffer temperature of the boiler automat, RAM 0x66; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatBufferTemp is Wolf.HcGa315AutomatBufferTemp;

  /** flow temperature of the boiler automat, RAM 0x68; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatSupplyTemp is Wolf.HcGa315AutomatSupplyTemp;
}
