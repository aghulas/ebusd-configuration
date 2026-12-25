import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";
import "./hypotheses_inc.tsp";
import "./bits_inc.tsp";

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
// and their reads). Read only. Evidence: wtc15a-sw0306-third-party-reads and wtc15a-sw0306-total-counters.
//
// InstallerParameters6, InstallerParameters7, Counters, TotalBurnerStarts and TotalBurnerHours are
// the requests the reporter sent, byte for byte: keep their blocks and lengths. A memory read of
// another area or length was not tried on this software, and a read of area 0 restarted that
// automat. The others keep the area and the length of the first two and start at another address:
// InstallerParameters12, 13 and TotalOperatingHours were answered on 2026-12-25 (third-party data), the rest
// was not seen answered.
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
  // Table 0003362 places P34 at RAM 0x82 (EEPROM 0x19), mask 0x0f.
  // E5, E6 and EF matched 5, 6 and 15 minutes. Disabling P34 on the panel moved EF to E0 and back on restoration.
  // The byte between P36 and P37 is independent.

  /** heating-specialist parameters P31, P32, P34, P36, P37, P41 and P51, EEPROM 0x17 to 0x22 */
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
  @Ebus.example(
    "P34 disabled on the panel (---), 0 minutes",
    "50 00 d3 b2 17",
    "00 23 02 e0 6e 82 54 54 54 43 1e 3c 62"
  )
  model InstallerParameters6 {
    /** maximum flow temperature (parameter P31) */
    SupplyMaxTemp: temp0;

    /** flow switching difference (parameter P32) */
    @unit("K")
    SupplySwitchDiff: UCH;

    /** burner short-cycle lock (parameter P34) */
    @unit("min")
    BurnerBlockingTime: BI0_4;

    @maxLength(2)
    ign1: IGN;

    /** minimum boiler rating (parameter P36) */
    @values(_ratingPercent)
    @unit("%")
    LoadMin: U1L;

    @maxLength(1)
    ign2: IGN;

    /** maximum rating in heating operation (parameter P37) */
    @values(_ratingPercent)
    @unit("%")
    LoadMaxHeating: U1L;

    /** pump run-on time after heating operation (parameter P41) */
    @unit("min")
    PumpRunOnHeating: BI0_6;

    @maxLength(2)
    ign3: IGN;

    // The table masks three bits (0x07) and stores the value as minus three minus the panel
    // value; bits 3 to 7 are not part of it and are not read.
    /** hot-water switching difference (parameter P51), as the panel shows it */
    @values(_dhwSwitchDiffGa)
    @unit("K")
    DHWSwitchDiff: BI0_3;
  }

  // Twelve bytes from 0x23. The byte at 0x27, not 0x21, followed P52.
  /** heating-specialist parameters P20, P38, P50, P52 and P53, EEPROM 0x23 to 0x2e */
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
  @Ebus.example(
    "P50 set to 14 K on the panel",
    "50 00 e7 b2 23",
    "00 0e 7f 04 00 3c 50 51 34 0f 8f 09 01"
  )
  model InstallerParameters7 {
    /** flow temperature excess while the hot water is loaded (parameter P50) */
    @unit("K")
    DHWBoostTemp: UCH;

    /** maximum rating in hot-water operation (parameter P38) */
    @values(_ratingPercent)
    @unit("%")
    LoadMaxDHW: U1L;

    @maxLength(2)
    ign1: IGN;

    /** maximum hot-water load time (parameter P52) */
    @unit("min")
    DHWLoadTimeMax: UCH;

    @maxLength(3)
    ign2: IGN;

    /** hot-water reduction in setback (parameter P53): the panel shows it negative, 15 is -15 K */
    @values(_storageSetbackGa)
    @unit("K")
    DHWSetbackReduction: UCH;

    @maxLength(2)
    ign3: IGN;

    /** outside sensor correction (parameter P20) */
    OutsideTempCorrection: temp0sk;
  }

  // Eight more settings of the bytes InstallerParameters6 and 7 read, in messages of their own so
  // that those keep their fields. The coding is that of the vendor tool, which showed the expected
  // value for three sets of bytes on a simulated 03.06 automat; the bytes of this automat are in
  // the answers above (0x19 to 0x2d) and decode inside the ranges of the tool. Both requests were answered on
  // 2026-12-25: P11, P21, P22, P39 and P40 agree with the settings its owner had noted before, without a fresh reading
  // of the panel; P44, P45 and P71 are hidden there, so not checked. Evidence:
  // vendor-tool-wtc-a-settings-coding-2026-12-24, wtc15a-sw0306-third-party-reads.
  // P44: on a combi boiler (P60 to P62) the byte 0x2a has another use, not established here. How
  // the "off" of the manual is stored is not known.

  /** heating-specialist parameters P11, P21, P40 and P71, EEPROM 0x19 to 0x24 */
  @inherit(memr)
  @zz(0xf6)
  @ext(0xdd, 0xb2, 0x19)
  @Ebus.example(
    "P11 natural gas, P71 on, P21 1, P40 off",
    "50 00 dd b2 19",
    "00 ef 6e 82 54 54 54 43 1e 3c 62 0f 7f"
  )
  model InstallerParameters12 {
    /** gas type (parameter P11) */
    @values(_gasType)
    GasType: BI4_2;

    /** eBUS supply (parameter P71) */
    @values(_onoff)
    EbusSupply: BI6;

    @maxLength(5)
    ign1: IGN;

    /** building type, 0 or 1 (parameter P21) */
    BuildingType: BI6;

    /** continuous run of the pump in heating operation (parameter P40) */
    @values(_onoff)
    PumpContinuous: BI7;

    @maxLength(5)
    ign2: IGN;
  }

  /** heating-specialist parameters P22, P39, P44 and P45, EEPROM 0x22 to 0x2d */
  @inherit(memr)
  @zz(0xf6)
  @ext(0xe6, 0xb2, 0x22)
  @Ebus.example(
    "P45 60 %, P39 0.4 %, P44 4 K, P22 4.5",
    "50 00 e6 b2 22",
    "00 62 0f 7f 04 00 3c 50 51 34 0f 8f 09"
  )
  model InstallerParameters13 {
    /** hot-water pump rating (parameter P45) */
    @factor(5)
    @unit("%")
    PumpLoadDHW: BI3_5;

    @maxLength(2)
    ign1: IGN;

    /** O2 correction (parameter P39) */
    @divisor(10)
    @unit("%")
    O2Correction: SCH;

    @maxLength(4)
    ign2: IGN;

    /** control difference at the hydraulic separator (parameter P44) */
    @unit("K")
    SeparatorControlDiff: BI0_4;

    @maxLength(2)
    ign3: IGN;

    /** steepness of the heating curve (parameter P22) */
    @divisor(2)
    GradientCurve: UCH;
  }

  // --- Info values I40 and I41 (50 00, area 3), read only ---
  // Twelve bytes from 0xf0. Bytes 5 and 6 are I40 high byte first, byte 7 is I41: 699 starts
  // and 237 h, then 700 and 238, each as the panel showed them, and 861 and 210 on an earlier
  // day. Both count since a reset, so the starts can be lower on a later day. On SW0306, the panel
  // showed 255 h for byte 0xff. Consecutive polls showed I41 going from 255 to 0 while
  // I40 stayed at 863. Use U1L to preserve the full byte, including 0xff.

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
  @Ebus.example(
    "I40 841 and I41 255 h (0xff confirmed on the panel)",
    "50 00 68 b3 f0",
    "00 03 ff 35 03 03 49 ff 36 0f 00 ff 00"
  )
  @Ebus.example(
    "I40 863 and I41 0 h after rollover",
    "50 00 68 b3 f0",
    "00 ff ff 36 03 03 5f 00 0a ff 00 ff 00"
  )
  model Counters {
    @maxLength(4)
    ign1: IGN;

    /** burner starts since reset (info value I40) */
    BurnerStarts: UIR;

    /** burner operating hours since reset (info value I41) */
    @unit("h")
    BurnerHours: U1L;

    @maxLength(5)
    ign2: IGN;
  }

  // --- The rest of the block, 0x30 to 0x3b: the coding is that of the vendor tool, but no answer of
  // a 03.06 automat with these bytes is on record. Hypothesis at the user level NOT_YET_CONFIRMED,
  // record of the workbench ---

  /** heating-specialist parameters P13, P14, P15, P17, P18, P23, P30, P33, P35, P70, P72, A7, A8, A9, A12 and A13, EEPROM 0x30 to 0x3b; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @zz(0xf6)
  model InstallerParameters14 is Wolf.HcGa306InstallerParameters14;

  // Area 2 stores individual starts and whole hours. The panel truncates them in
  // groups of 1024 starts and 100 hours. I40 and I41 are separate resettable counters.
  /** Total burner starts (I42) */
  @inherit(memr)
  @zz(0xf6)
  @ext(0x34, 0xb2, 0xf0)
  @Ebus.example(
    "263090 starts",
    "50 00 34 b2 f0",
    "00 b2 03 04 ff ff ff ff ff ff ff ff ff"
  )
  model TotalBurnerStarts {
    value: U3N;

    @maxLength(9)
    ign1: IGN;
  }

  /** Total burner hours (I43) */
  @inherit(memr)
  @zz(0xf6)
  @ext(0x20, 0xb2, 0xe4)
  @Ebus.example(
    "25729 hours",
    "50 00 20 b2 e4",
    "00 09 00 d3 0a 00 09 00 1c a8 02 81 64"
  )
  model TotalBurnerHours {
    @maxLength(10)
    ign1: IGN;

    @unit("h")
    value: UIN;
  }

  // Three bytes from 0xeb, in the area and length of the other reads; answered on 2026-12-25, 24 counts
  // after 23 h 09 min. The same bytes in the answers of TotalBurnerHours went up by 1294 in 1298 hours.
  /** total operating hours, mains on */
  @inherit(memr)
  @zz(0xf6)
  @ext(0x2f, 0xb2, 0xeb)
  @Ebus.example(
    "174132 hours",
    "50 00 2f b2 eb",
    "00 34 a8 02 85 64 d7 03 04 ff ff ff ff"
  )
  model TotalOperatingHours {
    @unit("h")
    value: U3N;

    @maxLength(9)
    ign1: IGN;
  }
}
