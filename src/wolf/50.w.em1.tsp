import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";

using Ebus;
using Ebus.Num;
using Ebus.Dtm;

namespace Wolf;

// Exchange between the room controller (QQ 0x30) and heating module #1 (ZZ 0x50).
namespace em1 {
  /** room-controller / heating-module exchange */
  @passive
  @qq(0x30)
  @Ebus.example(
    "supplyhcsettemp 49.3, roomtemp 27, supplyhctemp -, outsidetemp 11.0",
    "50 14 01 00 31 4d 1b 08 ff",
    "00 00 00 80 00 0b 04 a4 10"
  )
  model HcMode is Wolf.HcMode;

  // Settings of the heating circuit, read and written, taken only from source address 0xff
  // (`write -s ff`), the flow limits too: from the address of ebusd they are acknowledged and
  // not taken, unlike on the heating modules 0x51 and 0x52. Address 0x50 answers as the same
  // device as 0x15: a value written here is read back at 0x15 as well.

  /** normal room temperature setpoint */
  @wcrc(0x05, 0x00)
  @inherit(crcr, crcw)
  @Ebus.example("value 21.0", "50 22 70 05 00", "d2 00")
  model RoomNormalTemp {
    @minValue(16)
    @maxValue(35)
    @step(0.5)
    value: otemp10;
  }

  /** setback room temperature setpoint */
  @wcrc(0x08, 0x00)
  @inherit(crcr, crcw)
  @Ebus.example("value 15.5", "50 22 58 08 00", "9b 00")
  model RoomSetbackTemp {
    // 10.0 to 21.5: no range here, a bound of an integer type cannot be fractional
    value: otemp10;
  }

  /** room temperature setpoint of the frost protection */
  @wcrc(0x14, 0x0a)
  @inherit(crcr, crcw)
  @Ebus.example("value 9.5", "50 22 96 14 0a", "5f 00")
  model RoomFrostProtectionTemp {
    @minValue(4)
    @maxValue(16)
    @step(0.5)
    value: otemp10;
  }

  /** steepness of the heating curve */
  @wcrc(0x0e, 0x01)
  @inherit(crcr, crcw)
  @Ebus.example("value 9.5", "50 22 cd 0e 01", "5f 00")
  model GradientCurve {
    // 2.5 to 40.0: no range here, for the same reason
    @divisor(10)
    value: SIN;
  }

  /** outside temperature of the summer / winter changeover; -40.0 = off */
  @wcrc(0x16, 0x01)
  @inherit(crcr, crcw)
  @Ebus.example("value 19.5", "50 22 25 16 01", "c3 00")
  model SummerWinterChangeOverTemp {
    @in(false)
    @minValue(-40)
    @maxValue(30)
    @step(0.5)
    value: otemp10;

    @out(true)
    @minValue(8)
    @maxValue(30)
    @step(0.5)
    Value: otemp10;
  }

  /** maximum flow temperature */
  @wcrc(0x28, 0x00)
  @inherit(crcr, crcwi)
  @Ebus.example("value 81.5", "50 22 64 28 00", "2f 03")
  model SupplyMaxTemp {
    @minValue(8)
    @maxValue(82)
    @step(0.5)
    value: otemp10;
  }

  /** minimum flow temperature */
  @wcrc(0x2b, 0x01)
  @inherit(crcr, crcwi)
  @Ebus.example("value 8.5", "50 22 81 2b 01", "55 00")
  model SupplyMinTemp {
    @minValue(8)
    @maxValue(82)
    @step(0.5)
    value: otemp10;
  }

  // --- Other setting of the heating circuit. Address 0x50 is the system
  // manager's own direct heating circuit, the same device as 0x15 (same software version), not
  // a WCM-EM add-on module like 0x51 and 0x52: two WCM-EM modules are installed, at 0x51 and
  // 0x52. It answers this register read with the value of 0x15, so it duplicates the
  // system manager's. ---

  // Written: 0 to 20 in steps of 0.5, as on the room units (83277504 p. 60).
  /** boiler boost offset */
  @wcrc(0x11, 0x01)
  @inherit(crcr, crcwi)
  @Ebus.example("value 2.0", "50 22 ed 11 01", "14 00")
  model BoilerMCBoostTemp {
    @in(false)
    value: diff10;

    @out(true)
    @minValue(0)
    @maxValue(20)
    @step(0.5)
    Value: diff10;
  }

  // --- System clock, read side (writes are a separate lot) ---

  /** day of the week */
  @ext(0x61, 0x21, 0x01)
  @Ebus.example("value Wednesday", "50 22 61 21 01", "03 00")
  model SystemWeekday is CrcRead<weekday>;

  /** day of the month */
  @ext(0x85, 0x22, 0x01)
  @Ebus.example("value 18", "50 22 85 22 01", "12 00")
  model SystemDay is CrcRead<SIN>;

  /** month */
  @ext(0xd9, 0x23, 0x01)
  @Ebus.example("value November", "50 22 d9 23 01", "0b 00")
  model SystemMonth is CrcRead<month>;

  /** year */
  @ext(0x11, 0x24, 0x01)
  @Ebus.example("value 26", "50 22 11 24 01", "1a 00")
  model SystemYear is CrcRead<SIN>;

  // Hour, minute and second of the clock: values of the time of day, without the unit of a
  // duration.

  /** hour */
  @ext(0x4d, 0x25, 0x01)
  @Ebus.example("value 15", "50 22 4d 25 01", "0f 00")
  model SystemHour is CrcRead<SIN>;

  /** minute */
  @ext(0xa9, 0x26, 0x01)
  @Ebus.example("value 26", "50 22 a9 26 01", "1a 00")
  model SystemMinute is CrcRead<SIN>;

  /** second */
  @ext(0xf5, 0x27, 0x01)
  @Ebus.example("value 59", "50 22 f5 27 01", "3b 00")
  model SystemSecond is CrcRead<SIN>;

  // --- Weekly circulation program, read and written (from the address of ebusd): three
  // switch-time slots per day ---

  /** Monday slot 1 */
  @wcrc(0x10, 0x1a)
  @Ebus.example(
    "totime 00:00, toenabled Disabled, fromtime 00:00, fromenabled Disabled",
    "50 22 aa 10 1a",
    "80 80"
  )
  model CircProgramMon1 is SwitchTimesSetting;

  /** Monday slot 2 */
  @wcrc(0x11, 0x1a)
  model CircProgramMon2 is SwitchTimesSetting;

  /** Monday slot 3 */
  @wcrc(0x12, 0x1a)
  model CircProgramMon3 is SwitchTimesSetting;

  /** Tuesday slot 1 */
  @wcrc(0x20, 0x1a)
  @Ebus.example(
    "totime 00:00, toenabled Disabled, fromtime 00:00, fromenabled Disabled",
    "50 22 26 20 1a",
    "80 80"
  )
  model CircProgramTue1 is SwitchTimesSetting;

  /** Tuesday slot 2 */
  @wcrc(0x21, 0x1a)
  model CircProgramTue2 is SwitchTimesSetting;

  /** Tuesday slot 3 */
  @wcrc(0x22, 0x1a)
  model CircProgramTue3 is SwitchTimesSetting;

  /** Wednesday slot 1 */
  @wcrc(0x30, 0x1a)
  @Ebus.example(
    "totime 00:00, toenabled Disabled, fromtime 00:00, fromenabled Disabled",
    "50 22 96 30 1a",
    "80 80"
  )
  model CircProgramWed1 is SwitchTimesSetting;

  /** Wednesday slot 2 */
  @wcrc(0x31, 0x1a)
  model CircProgramWed2 is SwitchTimesSetting;

  /** Wednesday slot 3 */
  @wcrc(0x32, 0x1a)
  model CircProgramWed3 is SwitchTimesSetting;

  /** Thursday slot 1 */
  @wcrc(0x40, 0x1a)
  @Ebus.example(
    "totime 00:00, toenabled Disabled, fromtime 00:00, fromenabled Disabled",
    "50 22 62 40 1a",
    "80 80"
  )
  model CircProgramThu1 is SwitchTimesSetting;

  /** Thursday slot 2 */
  @wcrc(0x41, 0x1a)
  model CircProgramThu2 is SwitchTimesSetting;

  /** Thursday slot 3 */
  @wcrc(0x42, 0x1a)
  model CircProgramThu3 is SwitchTimesSetting;

  /** Friday slot 1 */
  @wcrc(0x50, 0x1a)
  @Ebus.example(
    "totime 00:00, toenabled Disabled, fromtime 00:00, fromenabled Disabled",
    "50 22 d2 50 1a",
    "80 80"
  )
  model CircProgramFri1 is SwitchTimesSetting;

  /** Friday slot 2 */
  @wcrc(0x51, 0x1a)
  model CircProgramFri2 is SwitchTimesSetting;

  /** Friday slot 3 */
  @wcrc(0x52, 0x1a)
  model CircProgramFri3 is SwitchTimesSetting;

  /** Saturday slot 1 */
  @wcrc(0x60, 0x1a)
  @Ebus.example(
    "totime 00:00, toenabled Disabled, fromtime 00:00, fromenabled Disabled",
    "50 22 5e 60 1a",
    "80 80"
  )
  model CircProgramSat1 is SwitchTimesSetting;

  /** Saturday slot 2 */
  @wcrc(0x61, 0x1a)
  model CircProgramSat2 is SwitchTimesSetting;

  /** Saturday slot 3 */
  @wcrc(0x62, 0x1a)
  model CircProgramSat3 is SwitchTimesSetting;

  /** Sunday slot 1 */
  @wcrc(0x70, 0x1a)
  @Ebus.example(
    "totime 00:00, toenabled Disabled, fromtime 00:00, fromenabled Disabled",
    "50 22 ee 70 1a",
    "80 80"
  )
  model CircProgramSun1 is SwitchTimesSetting;

  /** Sunday slot 2 */
  @wcrc(0x71, 0x1a)
  model CircProgramSun2 is SwitchTimesSetting;

  /** Sunday slot 3 */
  @wcrc(0x72, 0x1a)
  model CircProgramSun3 is SwitchTimesSetting;

  // --- Weekly hot-water program, read and written (from the address of ebusd): three
  // switch-time slots per day. It is the program the installation applies ---

  /** Monday slot 1 */
  @wcrc(0x10, 0x17)
  @Ebus.example(
    "totime 16:00, toenabled Enabled, fromtime 09:00, fromenabled Enabled",
    "50 22 a7 10 17",
    "40 24"
  )
  model DHWProgramMon1 is SwitchTimesSetting;

  /** Monday slot 2 */
  @wcrc(0x11, 0x17)
  model DHWProgramMon2 is SwitchTimesSetting;

  /** Monday slot 3 */
  @wcrc(0x12, 0x17)
  model DHWProgramMon3 is SwitchTimesSetting;

  /** Tuesday slot 1 */
  @wcrc(0x20, 0x17)
  @Ebus.example(
    "totime 16:00, toenabled Enabled, fromtime 09:00, fromenabled Enabled",
    "50 22 2b 20 17",
    "40 24"
  )
  model DHWProgramTue1 is SwitchTimesSetting;

  /** Tuesday slot 2 */
  @wcrc(0x21, 0x17)
  model DHWProgramTue2 is SwitchTimesSetting;

  /** Tuesday slot 3 */
  @wcrc(0x22, 0x17)
  model DHWProgramTue3 is SwitchTimesSetting;

  /** Wednesday slot 1 */
  @wcrc(0x30, 0x17)
  @Ebus.example(
    "totime 00:00, toenabled Disabled, fromtime 00:00, fromenabled Disabled",
    "50 22 9b 30 17",
    "80 80"
  )
  model DHWProgramWed1 is SwitchTimesSetting;

  /** Wednesday slot 2 */
  @wcrc(0x31, 0x17)
  model DHWProgramWed2 is SwitchTimesSetting;

  /** Wednesday slot 3 */
  @wcrc(0x32, 0x17)
  model DHWProgramWed3 is SwitchTimesSetting;

  /** Thursday slot 1 */
  @wcrc(0x40, 0x17)
  @Ebus.example(
    "totime 16:00, toenabled Enabled, fromtime 09:00, fromenabled Enabled",
    "50 22 6f 40 17",
    "40 24"
  )
  model DHWProgramThu1 is SwitchTimesSetting;

  /** Thursday slot 2 */
  @wcrc(0x41, 0x17)
  model DHWProgramThu2 is SwitchTimesSetting;

  /** Thursday slot 3 */
  @wcrc(0x42, 0x17)
  model DHWProgramThu3 is SwitchTimesSetting;

  /** Friday slot 1 */
  @wcrc(0x50, 0x17)
  @Ebus.example(
    "totime 16:00, toenabled Enabled, fromtime 09:00, fromenabled Enabled",
    "50 22 df 50 17",
    "40 24"
  )
  model DHWProgramFri1 is SwitchTimesSetting;

  /** Friday slot 2 */
  @wcrc(0x51, 0x17)
  model DHWProgramFri2 is SwitchTimesSetting;

  /** Friday slot 3 */
  @wcrc(0x52, 0x17)
  model DHWProgramFri3 is SwitchTimesSetting;

  /** Saturday slot 1 */
  @wcrc(0x60, 0x17)
  @Ebus.example(
    "totime 00:00, toenabled Disabled, fromtime 00:00, fromenabled Disabled",
    "50 22 53 60 17",
    "80 80"
  )
  model DHWProgramSat1 is SwitchTimesSetting;

  /** Saturday slot 2 */
  @wcrc(0x61, 0x17)
  model DHWProgramSat2 is SwitchTimesSetting;

  /** Saturday slot 3 */
  @wcrc(0x62, 0x17)
  model DHWProgramSat3 is SwitchTimesSetting;

  /** Sunday slot 1 */
  @wcrc(0x70, 0x17)
  @Ebus.example(
    "totime 00:00, toenabled Disabled, fromtime 00:00, fromenabled Disabled",
    "50 22 e3 70 17",
    "80 80"
  )
  model DHWProgramSun1 is SwitchTimesSetting;

  /** Sunday slot 2 */
  @wcrc(0x71, 0x17)
  model DHWProgramSun2 is SwitchTimesSetting;

  /** Sunday slot 3 */
  @wcrc(0x72, 0x17)
  model DHWProgramSun3 is SwitchTimesSetting;

  // --- Fault log, read side. HistorySelector selects the entry (0 = most recent); the other
  // fields return that entry's code, source and timestamp. Selecting an entry is a write (not
  // defined). The vendor tool's History tab writes it 0 to 9 as soon as the tab is shown, and
  // again on Read, and leaves it at 9 (simulator write test W5, 2026-12-19): what it reads is the
  // selector's position, not a fault. Named ErrorId until 3.9.0.

  /** selected fault-log entry (0 = most recent) */
  @ext(0xab, 0x9a, 0x0b)
  @Ebus.example("value 0", "50 22 ab 9a 0b", "00 00")
  model HistorySelector is CrcRead<SIN>;

  /** fault code of the selected entry */
  @ext(0xf7, 0x9b, 0x0b)
  @Ebus.example("value 0", "50 22 f7 9b 0b", "00 00")
  model ErrorCode is CrcRead<SIN>;

  /** fault type of the selected entry */
  @ext(0x3f, 0x9c, 0x0b)
  @Ebus.example("value 10", "50 22 3f 9c 0b", "0a 00")
  model ErrorType is CrcRead<SIN>;

  /** device that raised the selected entry */
  @ext(0x63, 0x9d, 0x0b)
  @Ebus.example("value 1", "50 22 63 9d 0b", "01 00")
  model ErrorDevice is CrcRead<SIN>;

  /** fault minute */
  @ext(0xdb, 0x9f, 0x0b)
  @Ebus.example("value 30", "50 22 db 9f 0b", "1e 00")
  model ErrorMinute is CrcRead<SIN>;

  /** fault hour */
  @ext(0xc7, 0xa0, 0x0b)
  @Ebus.example("value 3", "50 22 c7 a0 0b", "03 00")
  model ErrorHour is CrcRead<SIN>;

  /** fault day of the month */
  @ext(0x9b, 0xa1, 0x0b)
  @Ebus.example("value 7", "50 22 9b a1 0b", "07 00")
  model ErrorDay is CrcRead<SIN>;

  /** fault month */
  @ext(0x7f, 0xa2, 0x0b)
  @Ebus.example("value November", "50 22 7f a2 0b", "0b 00")
  model ErrorMonth is CrcRead<month>;

  /** fault year */
  @ext(0x23, 0xa3, 0x0b)
  @Ebus.example("value 26", "50 22 23 a3 0b", "1a 00")
  model ErrorYear is CrcRead<SIN>;
}
