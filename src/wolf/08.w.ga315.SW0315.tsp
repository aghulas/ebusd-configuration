import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";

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
  model Status is Wolf.GasAStatus;

  // --- Heating-specialist parameters in EEPROM (50 00, area 2), read only ---
  // Twelve bytes from 0x1b, the request and answer of one WTC 25-A. The vendor tool's table for
  // this software places P36, A11, P37, P40/P21/P41, P42, P43, P45/P51, P50, P38, P39 and the
  // cascade address in these bytes, and every byte read decodes inside the range of its
  // parameter; only P42 and P43 were compared with the display (60 and 70 %), and P43 followed
  // a change made on the boiler. The other bytes are left out until a value backs them.

  /** heating-specialist parameters P42 and P43, EEPROM 0x1b to 0x26 */
  @inherit(memr)
  @ext(0xdf, 0xb2, 0x1b)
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
  model OutsideTempCorrection {
    @maxLength(1)
    ign1: IGN;

    value: temp0sk;

    @maxLength(4)
    ign2: IGN;
  }
}
