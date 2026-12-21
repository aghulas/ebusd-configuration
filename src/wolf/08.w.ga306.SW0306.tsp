import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";

using Ebus;
using Ebus.Num;
using Ebus.Str;

namespace Wolf;

// Reads of a gas boiler automat of the WTC-A series that answers the scan with identification W,
// software 0306 and hardware 0301 (ZZ 0x08 from the file name), seen on WTC 15-A boilers.
// SW0306 in the file name makes ebusd load this file for that software only, in place of the
// controller file 08..hc, which is not meant for this boiler. The automat answers the scan at 08
// and at its second participant f6 with the same software and hardware; the reads below were
// sent to f6 and answered there, and no read of this software at 08 is on record, so each is
// addressed to f6. Established on one WTC 15-A, a single boiler (third-party data: panel changes
// and their reads). Read only. Evidence: wtc15a-sw0306-third-party-reads.
//
// The three requests are those the reporter sent, byte for byte: a memory read of another area
// or length was not tried on this software, and a read of area 0 restarted that automat.
namespace ga306 {
  // Message names: InstallerParameters6 and 7, since the metadata gives one meaning to a name
  // across the WTC-A files, and InstallerParameters / InstallerParameters2 read other parameters
  // in 08.w.ga315.
  // Each read carries the answers on record as examples: PB SB and the data of the request, the
  // data of the answer, without the length bytes, each beside what the panel showed.

  // --- Heating-specialist parameters in EEPROM (50 00, area 2), read only ---
  // The block runs from 0x17 to 0x3b with its check byte at 0x3c, as the vendor tool's table
  // 0003362 gives for hardware 03.01 (shared with software 03.15). Twelve bytes from 0x17. P31
  // at 0x17 followed a change on the panel (35, 36, 35 °C); P41 in the low six bits of 0x1f
  // (3 to 4 min moved 0x43 to 0x44); P51 in the low bits of 0x22 (-5 to -6 K moved 0x62 to 0x63).
  // The other bytes are left out until a value backs them; 0x21 is not P52 (it stayed while P52
  // changed) and is P43 by the table, hidden on the panel of that boiler.

  /** heating-specialist parameters P31, P41 and P51, EEPROM 0x17 to 0x22 */
  @inherit(memr)
  @zz(0xf6)
  @ext(0xd3, 0xb2, 0x17)
  @Ebus.example(
    "P31 35 °C and P51 -5 K, as on the panel",
    "50 00 d3 b2 17",
    "00 23 02 ef 6e 82 54 54 54 43 1e 3c 62"
  )
  @Ebus.example(
    "P31 changed to 36 °C on the panel",
    "50 00 d3 b2 17",
    "00 24 02 ef 6e 82 54 54 54 43 1e 3c 62"
  )
  model InstallerParameters6 {
    /** maximum flow temperature (parameter P31) */
    SupplyMaxTemp: temp0;

    @maxLength(7)
    ign1: IGN;

    /** pump run-on time after heating operation (parameter P41) */
    @unit("min")
    PumpRunOnHeating: BI0_6;

    @maxLength(2)
    ign2: IGN;

    // The table masks three bits (0x07) and stores the value as minus three minus the panel
    // value; the library's narrowest field from bit 0 has four. Bit 3 was 0 in every read; a
    // raw value of 8 or more, which the list does not name, would show as a number.
    /** hot-water switching difference (parameter P51), as the panel shows it */
    @values(_dhwSwitchDiffGa)
    @unit("K")
    DHWSwitchDiff: BI0_4;
  }

  // Twelve bytes from 0x23. P52 at 0x27 in minutes: 60 to 55 min moved 0x3c to 0x37 and nothing
  // else in the block. P20 at 0x2e, P50 at 0x23 and P38 at 0x24 by the table are left out:
  // none was compared with the panel in a read on record.

  /** heating-specialist parameter P52, EEPROM 0x23 to 0x2e */
  @inherit(memr)
  @zz(0xf6)
  @ext(0xe7, 0xb2, 0x23)
  @Ebus.example(
    "P52 changed to 55 min on the panel",
    "50 00 e7 b2 23",
    "00 0f 7f 04 00 37 50 51 34 0f 8f 09 01"
  )
  @Ebus.example(
    "P52 back to 60 min",
    "50 00 e7 b2 23",
    "00 0f 7f 04 00 3c 50 51 34 0f 8f 09 01"
  )
  model InstallerParameters7 {
    @maxLength(4)
    ign1: IGN;

    /** maximum hot-water load time (parameter P52) */
    @unit("min")
    DHWLoadTimeMax: UCH;

    @maxLength(7)
    ign2: IGN;
  }

  // --- Info values I40 and I41 (50 00, area 3), read only ---
  // Twelve bytes from 0xf0. Bytes 5 and 6 are I40 high byte first, byte 7 is I41: 699 starts
  // and 237 h, then 700 and 238, each as the panel showed them, and 861 and 210 on an earlier
  // day. Both count since a reset, so the starts can be lower on a later day. The reporter's own
  // file gives 0 to 999 for I40; a value of I41 above 255, a wrap of the byte or a higher
  // byte elsewhere, was never seen.

  /** burner starts and hours since reset (info values I40 and I41), area 3 from 0xf0 */
  @inherit(memr)
  @zz(0xf6)
  @ext(0x68, 0xb3, 0xf0)
  @Ebus.example(
    "I40 699 and I41 237 h, as on the panel",
    "50 00 68 b3 f0",
    "00 03 ff 35 03 02 bb ed 28 3c 00 ff 00"
  )
  @Ebus.example(
    "I40 700 and I41 238 h, as on the panel",
    "50 00 68 b3 f0",
    "00 03 ff 35 03 02 bc ee 30 3c 00 ff 00"
  )
  model Counters {
    @maxLength(4)
    ign1: IGN;

    /** burner starts since reset (info value I40) */
    BurnerStarts: UIR;

    /** burner operating hours since reset (info value I41) */
    @unit("h")
    BurnerHours: UCH;

    @maxLength(5)
    ign2: IGN;
  }
}
