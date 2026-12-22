import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";
import "./hypotheses_inc.tsp";

using Ebus;
using Ebus.Num;

namespace Wolf;

@zz(0x75) // room unit of heating circuit #2 (FS)
namespace fs2 {
  // Hypotheses (hypotheses/test-channel.toml of the workbench, h003 to h005, h023 to h025, h420 to h435): read-only messages
  // whose meaning comes from the vendor service tool's forms, not from a display comparison.
  // Level NOT_YET_CONFIRMED: hidden from a client without that level.

  /** fault code of the room unit, 0 when no fault is pending; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model ErrorStatus is Wolf.HcErrorStatus;

  /** start optimisation the room unit currently applies, in minutes; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model CurrentStartOptimisation is Wolf.HcCurrentStartOptimisation;

  /** hot-water switching differential (P602), below the setpoint; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model DHWSwitchDiff is Wolf.HcDHWSwitchDiff;

  /** enables the hot-water setpoints, off or on; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model DHWSetpointEnable is Wolf.HcDHWSetpointEnable;

  /** set when the circuit is a hot-water circuit (bit 0x40 of register 104); hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model DHWCircuit is Wolf.HcCircuitFlags;

  /** start time of the legionella protection (P607), in quarter hours since midnight; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model LegionellaStartTime is Wolf.HcLegionellaStartTime;

  /** presence override of the room unit, present or absent; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model Presence is Wolf.HcPresence;

  /** function of input H1 of the room unit; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model InputH1Function is Wolf.HcInputH1Function;

  /** delay WTC of the vendor form, in seconds; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model WTCDelay is Wolf.HcWTCDelay;

  /** screed drying function; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model ScreedDryingFunction is Wolf.HcScreedDryingFunction;

  /** switch-on advance, raw value divided by 5 as the vendor form scales it, 0 = off; unit not on the form; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model SwitchOnAdvance is Wolf.HcSwitchOnAdvance;

  // Heat demand, passive: sent by this room unit (QQ 0x70, its master address) to master
  // 0xf1, whose slave address has no file of its own. 0xf1 is the cascade manager on the
  // installation this was established on; a single boiler without one is reported to have
  // the same master.

  /** heat demand of the room unit, sent to master 0xf1 (the cascade manager where one is fitted) */
  @passive
  @qq(0x70)
  @zz(0xf1)
  @Ebus.example(
    "status 85, heatdemandtemp 7.0, modulation -, dhwsettemp -",
    "05 07 55 ff 70 00 00 80 ff ff ff"
  )
  model PowerDemand is Wolf.PowerDemand;

  // Values of the heating circuit, read side only.

  /** flow temperature the heating circuit requests from the heat source */
  @Ebus.example("value 45.0", "50 22 b8 02 00", "c2 01")
  model HeatDemandTemp is Wolf.HeatDemandTemp;

  /** flow setpoint of the heating circuit */
  @Ebus.example("value 43.0", "50 22 2c 04 00", "ae 01")
  model SupplyHCSetTemp is Wolf.SupplyHCSetTemp;

  /** outside temperature */
  @Ebus.example("value 15.0", "50 22 74 0c 00", "96 00")
  model OutsideTemp is Wolf.OutsideTemp;

  /** outside temperature, weighted over time */
  @Ebus.example("value 13.4", "50 22 7e 0c 0a", "86 00")
  model OutsideWeightedTemp is Wolf.OutsideWeightedTemp;

  /** room temperature */
  @Ebus.example("value 28.2", "50 22 ec 11 00", "1a 01")
  model RoomTemp is Wolf.RoomTemp;

  /** room setpoint in effect */
  @Ebus.example("value 8.0", "50 22 08 12 00", "50 00")
  model RoomSetpointTemp is Wolf.RoomSetpointTemp;

  /** outside temperature, mixed */
  @Ebus.example("value 9.2", "50 22 5a 1a 0a", "5c 00")
  model OutsideMixedTemp is Wolf.OutsideMixedTemp;

  /** heating circuit type, read only */
  @Ebus.example("value Radiator70", "50 22 19 73 09", "03 00")
  model HeatingCircuitType is Wolf.HeatingCircuitType;

  /** operating mode */
  @Ebus.example("value HeatingProgram1", "50 22 09 12 01", "0b 00")
  model OperatingMode is Wolf.OperatingMode;

  /** software version, major part */
  @Ebus.example("value 327", "50 22 45 99 01", "47 01")
  model VersionMajor is Wolf.UnitVersionMajor;

  /** software version, minor part */
  @Ebus.example("value 26", "50 22 a1 9a 01", "1a 00")
  model VersionMinor is Wolf.UnitVersionMinor;

  // Hot-water settings as the room unit stores them, read only; the system manager prepares
  // the hot water on this installation, its values are the ones in use.

  /** priority of the hot water loading over the heating circuit */
  @Ebus.example("value Parallel", "50 22 d8 23 00", "02 00")
  model DHWLoadingPriority is Wolf.UnitDHWLoadingPriority;

  /** reduced hot-water setpoint */
  @Ebus.example("value 40.0", "50 22 12 8a 02", "90 01")
  model DHWSetbackTemp is Wolf.UnitDHWSetbackTemp;

  /** maximum hot-water temperature */
  @Ebus.example("value 60.0", "50 22 ad 81 01", "58 02")
  model DHWMaxTemp is Wolf.UnitDHWMaxTemp;

  /** day of the legionella protection */
  @Ebus.example("value Friday", "50 22 5d 01 01", "05 00")
  model DHWLegionellaDay is Wolf.UnitDHWLegionellaDay;

  /** running time of the circulation pump during the legionella protection */
  @Ebus.example("value 180", "50 22 29 b1 09", "b4 00")
  model LegionellaCirculationTime is Wolf.UnitLegionellaCirculationTime;

  /** hot water setpoint of the legionella protection */
  @Ebus.example("value 60.0", "50 22 3d 87 05", "58 02")
  model LegionellaSetpoint is Wolf.UnitLegionellaSetpoint;

  /** day of the start of summer time */
  @Ebus.example("value 25", "50 22 09 de fd", "19 00")
  model SummerTimeStartDay is Wolf.UnitSummerTimeStartDay;

  /** month of the start of summer time */
  @Ebus.example("value March", "50 22 55 df fd", "03 00")
  model SummerTimeStartMonth is Wolf.UnitSummerTimeStartMonth;

  /** day of the end of summer time */
  @Ebus.example("value 25", "50 22 49 e0 fd", "19 00")
  model SummerTimeEndDay is Wolf.UnitSummerTimeEndDay;

  /** month of the end of summer time */
  @Ebus.example("value October", "50 22 15 e1 fd", "0a 00")
  model SummerTimeEndMonth is Wolf.UnitSummerTimeEndMonth;

  // Clock of the room unit, read only.

  /** clock of the room unit, day of the month */
  @Ebus.example("value 1", "50 22 85 22 01", "01 00")
  model SystemDay is Wolf.UnitSystemDay;

  /** clock of the room unit, month */
  @Ebus.example("value December", "50 22 d9 23 01", "0c 00")
  model SystemMonth is Wolf.UnitSystemMonth;

  /** clock of the room unit, year on two digits */
  @Ebus.example("value 26", "50 22 11 24 01", "1a 00")
  model SystemYear is Wolf.UnitSystemYear;

  /** clock of the room unit, hour */
  @Ebus.example("value 10", "50 22 4d 25 01", "0a 00")
  model SystemHour is Wolf.UnitSystemHour;

  /** clock of the room unit, minute */
  @Ebus.example("value 40", "50 22 a9 26 01", "28 00")
  model SystemMinute is Wolf.UnitSystemMinute;

  // Fault log, read side: the entry selector is written by the vendor tool's History tab.

  /** selected fault-log entry (0 = most recent) */
  @Ebus.example("value 0", "50 22 ab 9a 0b", "00 00")
  model HistorySelector is Wolf.UnitHistorySelector;

  /** fault code of the selected entry */
  @Ebus.example("value 0", "50 22 f7 9b 0b", "00 00")
  model ErrorCode is Wolf.UnitErrorCode;

  /** fault type of the selected entry */
  @Ebus.example("value 3", "50 22 3f 9c 0b", "03 00")
  model ErrorType is Wolf.UnitErrorType;

  /** device that raised the selected entry */
  @Ebus.example("value 0", "50 22 63 9d 0b", "00 00")
  model ErrorDevice is Wolf.UnitErrorDevice;

  /** fault minute */
  @Ebus.example("value 51", "50 22 db 9f 0b", "33 00")
  model ErrorMinute is Wolf.UnitErrorMinute;

  /** fault hour */
  @Ebus.example("value 3", "50 22 c7 a0 0b", "03 00")
  model ErrorHour is Wolf.UnitErrorHour;

  /** fault day of the month */
  @Ebus.example("value 1", "50 22 9b a1 0b", "01 00")
  model ErrorDay is Wolf.UnitErrorDay;

  /** fault month */
  @Ebus.example("value September", "50 22 7f a2 0b", "09 00")
  model ErrorMonth is Wolf.UnitErrorMonth;

  /** fault year */
  @Ebus.example("value 0", "50 22 23 a3 0b", "00 00")
  model ErrorYear is Wolf.UnitErrorYear;

  // Settings, read and written. The room unit acknowledges a write from any master but takes
  // the value only from source address 0xff (`write -s ff`).

  /** normal room temperature setpoint */
  @wcrc(0x05, 0x00)
  @inherit(crcr, crcw)
  @Ebus.example("value 20.5", "50 22 70 05 00", "cd 00")
  model RoomNormalTemp {
    @minValue(16)
    @maxValue(35)
    @step(0.5)
    value: temp10;
  }

  // Read only here: on the test installation this address answers the setback and the frost
  // protection setpoints from the store of the room unit at 35 (one room unit addressed for
  // circuits 1 and 2): a write to 35 was read here within 3 s with no telegram in between.
  // Written through 35.w.fs1.

  /** setback room temperature setpoint, read only: seen to be the setpoint of room unit 1, written through 35.w.fs1 */
  @ext(0x58, 0x08, 0x00)
  @Ebus.example("value 13.5", "50 22 58 08 00", "87 00")
  model RoomSetbackTemp is CrcRead<temp10>;

  /** room temperature setpoint of the frost protection, read only: seen to be the setpoint of room unit 1, written through 35.w.fs1 */
  @ext(0x96, 0x14, 0x0a)
  @inherit(crcr)
  @Ebus.example("value 7.5", "50 22 96 14 0a", "4b 00")
  model RoomFrostProtectionTemp {
    @minValue(4)
    @maxValue(16)
    @step(0.5)
    value: temp10;
  }

  /** steepness of the heating curve */
  @wcrc(0x0e, 0x01)
  @inherit(crcr, crcw)
  @Ebus.example("value 19.5", "50 22 cd 0e 01", "c3 00")
  model GradientCurve {
    // 2.5 to 40.0: no range here, for the same reason
    @divisor(10)
    value: UIN;
  }

  /** outside temperature of the summer / winter changeover */
  @wcrc(0x16, 0x01)
  @inherit(crcr, crcw)
  @Ebus.example("value 14.5", "50 22 25 16 01", "91 00")
  model SummerWinterChangeOverTemp {
    @minValue(8)
    @maxValue(30)
    @step(0.5)
    value: temp10;
  }

  /** maximum flow temperature */
  @wcrc(0x28, 0x00)
  @inherit(crcr, crcwi)
  @Ebus.example("value 74.5", "50 22 64 28 00", "e9 02")
  model SupplyMaxTemp {
    @minValue(8)
    @maxValue(82)
    @step(0.5)
    value: temp10;
  }

  /** minimum flow temperature */
  @wcrc(0x2b, 0x01)
  @inherit(crcr, crcwi)
  @Ebus.example("value 8.5", "50 22 81 2b 01", "55 00")
  model SupplyMinTemp {
    @minValue(8)
    @maxValue(82)
    @step(0.5)
    value: temp10;
  }

  /** configured hot water setpoint */
  @wcrc(0x13, 0x00)
  @inherit(crcr, crcw)
  @Ebus.example("value 49.5", "50 22 54 13 00", "ef 01")
  model DHWSetpoint {
    @minValue(40)
    @maxValue(60)
    @step(0.5)
    value: temp10;
  }

  /** boiler boost offset: added to the flow setpoint for the demand to the heat source */
  @wcrc(0x11, 0x01)
  @inherit(crcr, crcwi)
  @Ebus.example("value 1.5", "50 22 ed 11 01", "0f 00")
  model BoilerMCBoostTemp {
    @minValue(0)
    @maxValue(20)
    @step(0.5)
    value: diff10;
  }

  /** temperature level during a holiday period */
  @wcrc(0x3d, 0x01)
  @inherit(crcr, crcw)
  @Ebus.example("value Setback", "50 22 a5 3d 01", "01 00")
  model HolidayTempLevel {
    value: holidayLevel;
  }

  // Control variation, vendor parameter 315 / 316 of the room unit. 1 is the value in service,
  // the factory setting "outside temperature". 0 was written and read back on 2026-11-19: the
  // modules then broadcast the constant flow setpoint of the circuit type (60 and 75 °C), as
  // the manual describes "constant flow". 2 and 3 were set with the vendor service tool on
  // 2026-12-01 on the unit of circuit 3 and read back: its entry "weather/room compensated"
  // wrote 2, "room compensated" wrote 3. With either, the room being above its setpoint, the
  // unit withdrew its heat demand. The tool lists the four entries in the order of the values.

  /** control variation of the heating circuit (parameter 315) */
  @wcrc(0x41, 0x01)
  @inherit(crcr, crcwi)
  @Ebus.example("value ConstantFlow", "50 22 25 41 01", "00 00")
  model ControlVariation {
    value: controlVariation;
  }

  // Holiday period: start and end date, three registers each, read and written from 0xff: day,
  // month and year, the calendar values (the operator's log reports the year set back to 0
  // when the start written is the day of the write).
  // On the test installation this address answers the six registers from the store of the room
  // unit at 35 (one room unit addressed for circuits 1 and 2, one holiday period): two writes to
  // 35 were read here within 13 s with no write to this address in between, and a write here
  // moved 35 as well. The write lines stay, since the unit keeps such a write in the same store;
  // a client writes the period through 35.w.fs1.

  /** day of the month on which the holiday period starts */
  @wcrc(0x1b, 0x01)
  @inherit(crcr, crcw)
  @Ebus.example("value 29", "50 22 0d 1b 01", "1d 00")
  model HolidayStartDay {
    @minValue(1)
    @maxValue(31)
    value: UIN;
  }

  /** month in which the holiday period starts */
  @wcrc(0x1c, 0x01)
  @inherit(crcr, crcw)
  @Ebus.example("value 9", "50 22 c5 1c 01", "09 00")
  model HolidayStartMonth {
    @minValue(1)
    @maxValue(12)
    value: UIN;
  }

  // The year on two digits (26 for 2026), as the unit's display and the vendor service tool show it;
  // 0 = no period. Read 26 and 27 for a period from 24 December to 1 January.
  /** year of the start date of the holiday period, two digits; 0 = no period */
  @wcrc(0x1d, 0x01)
  @inherit(crcr, crcw)
  @Ebus.example("value 24", "50 22 99 1d 01", "18 00")
  model HolidayStartYear {
    @minValue(0)
    @maxValue(99)
    value: UIN;
  }

  /** holiday start date, three registers read in one telegram, distributed to day/month/year */
  @crc(0x5c, 0x1b, 0x01, 0x1c, 0x01, 0x1d, 0x01)
  @inherit(crcr)
  @Ebus.example(
    "day 30, month 10, year 0",
    "50 22 d9 1b 01 1c 01 1d 01",
    "1e 00 0a 00 00 00"
  )
  model HolidayStart {
    @fills(HolidayStartDay)
    day: UIN;

    @fills(HolidayStartMonth)
    month: UIN;

    @fills(HolidayStartYear)
    year: UIN;
  }

  /** day of the month on which the holiday period ends */
  @wcrc(0x1e, 0x01)
  @inherit(crcr, crcw)
  @Ebus.example("value 2", "50 22 7d 1e 01", "02 00")
  model HolidayEndDay {
    @minValue(1)
    @maxValue(31)
    value: UIN;
  }

  /** month in which the holiday period ends */
  @wcrc(0x1f, 0x01)
  @inherit(crcr, crcw)
  @Ebus.example("value 10", "50 22 21 1f 01", "0a 00")
  model HolidayEndMonth {
    @minValue(1)
    @maxValue(12)
    value: UIN;
  }

  // The year on two digits, as for the start date; 0 = no period.
  /** year of the end date of the holiday period, two digits; 0 = no period */
  @wcrc(0x20, 0x01)
  @inherit(crcr, crcw)
  @Ebus.example("value 24", "50 22 3d 20 01", "18 00")
  model HolidayEndYear {
    @minValue(0)
    @maxValue(99)
    value: UIN;
  }

  /** holiday end date, three registers read in one telegram, distributed to day/month/year */
  @crc(0x5c, 0x1e, 0x01, 0x1f, 0x01, 0x20, 0x01)
  @inherit(crcr)
  @Ebus.example(
    "day 1, month 11, year 0",
    "50 22 0d 1e 01 1f 01 20 01",
    "01 00 0b 00 00 00"
  )
  model HolidayEnd {
    @fills(HolidayEndDay)
    day: UIN;

    @fills(HolidayEndMonth)
    month: UIN;

    @fills(HolidayEndYear)
    year: UIN;
  }

  // The register counts quarter hours: raw 3 is 45 min on the vendor service tool and on the
  // room-unit display (setting 503), whose range is 00:15 to 04:00, raw 1 to 16. The field is
  // scaled to minutes (factor 15), so ebusd reads and writes minutes while the register keeps its
  // raw value. Raw 0 switches the start optimisation off: the room-unit manual (83277504, p. 80,
  // P503) gives the settings as off or 00:15 to 04:00, the unit takes and returns 0, and the
  // operator of the test installation states that 0 is that off setting. Until 1.6.0 the field
  // carried the raw value as minutes, with the range 0 to 10.
  /** lead time of the optimised switch-on, in minutes (steps of 15); 0 = off */
  @wcrc(0x10, 0x01)
  @inherit(crcr, crcwi)
  @Ebus.example("value 30", "50 22 b1 10 01", "02 00")
  model SwitchOnRuntime {
    @minValue(0)
    @maxValue(240)
    @step(15)
    @factor(15)
    value: minutes;
  }

  // The vendor service tool lists "off" below 0 and stores it as +1.0 (raw 0a 00): its write of
  // "off" sent be 02 0a 00 and nothing else (simulator write test, 2026-12-19, W2). A reading of
  // +1.0 is therefore "off", and the read line takes -20 to 1 so that ebusd decodes it (with -20 to
  // 0 it refused the answer as out of range). The write line keeps -20 to 0: "off" is not written
  // through these definitions. Both fields are named "value" in the CSV.
  /** outside temperature below which the frost protection starts; 1.0 = off */
  @wcrc(0xbe, 0x02)
  @inherit(crcr, crcwi)
  @Ebus.example("value -0.5", "50 22 b2 be 02", "fb ff")
  model FrostProtectionLimitTemp {
    @in(false)
    @minValue(-20)
    @maxValue(1)
    @step(0.5)
    value: otemp10;

    @out(true)
    @minValue(-20)
    @maxValue(0)
    @step(0.5)
    Value: otemp10;
  }

  // Weekly heating programs, read side only: three switch-time slots per weekday.

  // Heating program 1. On the test installation this address answers it from the store of the
  // room unit at 35: a slot written there was read here within 3 s, both ways, with nothing on
  // the bus between, and a slot written here was acknowledged and not kept. Written through
  // 35.w.fs1.

  /** heating program 1, Monday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "totime 18:00, toenabled Enabled, fromtime 06:30, fromenabled Enabled",
    "50 22 a4 10 14",
    "48 1a"
  )
  model HCProgram1Mon1 is Wolf.HCProgram1Mon1;

  /** heating program 1, Monday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Mon2 is Wolf.HCProgram1Mon2;

  /** heating program 1, Monday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Mon3 is Wolf.HCProgram1Mon3;

  /** heating program 1, Tuesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "totime 22:30, toenabled Enabled, fromtime 06:30, fromenabled Enabled",
    "50 22 28 20 14",
    "5a 1a"
  )
  model HCProgram1Tue1 is Wolf.HCProgram1Tue1;

  /** heating program 1, Tuesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Tue2 is Wolf.HCProgram1Tue2;

  /** heating program 1, Tuesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Tue3 is Wolf.HCProgram1Tue3;

  /** heating program 1, Wednesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "toenabled Disabled, fromenabled Disabled",
    "50 22 98 30 14",
    "80 80"
  )
  model HCProgram1Wed1 is Wolf.HCProgram1Wed1;

  /** heating program 1, Wednesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Wed2 is Wolf.HCProgram1Wed2;

  /** heating program 1, Wednesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Wed3 is Wolf.HCProgram1Wed3;

  /** heating program 1, Thursday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "totime 18:00, toenabled Enabled, fromtime 06:30, fromenabled Enabled",
    "50 22 6c 40 14",
    "48 1a"
  )
  model HCProgram1Thu1 is Wolf.HCProgram1Thu1;

  /** heating program 1, Thursday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Thu2 is Wolf.HCProgram1Thu2;

  /** heating program 1, Thursday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Thu3 is Wolf.HCProgram1Thu3;

  /** heating program 1, Friday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "totime 18:00, toenabled Enabled, fromtime 06:30, fromenabled Enabled",
    "50 22 dc 50 14",
    "48 1a"
  )
  model HCProgram1Fri1 is Wolf.HCProgram1Fri1;

  /** heating program 1, Friday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Fri2 is Wolf.HCProgram1Fri2;

  /** heating program 1, Friday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Fri3 is Wolf.HCProgram1Fri3;

  /** heating program 1, Saturday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "toenabled Disabled, fromenabled Disabled",
    "50 22 50 60 14",
    "80 80"
  )
  model HCProgram1Sat1 is Wolf.HCProgram1Sat1;

  /** heating program 1, Saturday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Sat2 is Wolf.HCProgram1Sat2;

  /** heating program 1, Saturday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Sat3 is Wolf.HCProgram1Sat3;

  /** heating program 1, Sunday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "toenabled Disabled, fromenabled Disabled",
    "50 22 e0 70 14",
    "80 80"
  )
  model HCProgram1Sun1 is Wolf.HCProgram1Sun1;

  /** heating program 1, Sunday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Sun2 is Wolf.HCProgram1Sun2;

  /** heating program 1, Sunday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Sun3 is Wolf.HCProgram1Sun3;

  // Heating program 2. Answered from the store of the room unit at 35, like heating program 1: a
  // slot written to 35 was read here within 3 s, and a slot written here was acknowledged and not
  // kept (evidence/room-units-shared-store.md, section 4). Read only here, written through
  // 35.w.fs1.

  /** heating program 2, Monday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Mon1 is Wolf.HCProgram2Mon1;

  /** heating program 2, Monday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Mon2 is Wolf.HCProgram2Mon2;

  /** heating program 2, Monday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Mon3 is Wolf.HCProgram2Mon3;

  /** heating program 2, Tuesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Tue1 is Wolf.HCProgram2Tue1;

  /** heating program 2, Tuesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Tue2 is Wolf.HCProgram2Tue2;

  /** heating program 2, Tuesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Tue3 is Wolf.HCProgram2Tue3;

  /** heating program 2, Wednesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Wed1 is Wolf.HCProgram2Wed1;

  /** heating program 2, Wednesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Wed2 is Wolf.HCProgram2Wed2;

  /** heating program 2, Wednesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Wed3 is Wolf.HCProgram2Wed3;

  /** heating program 2, Thursday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Thu1 is Wolf.HCProgram2Thu1;

  /** heating program 2, Thursday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Thu2 is Wolf.HCProgram2Thu2;

  /** heating program 2, Thursday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Thu3 is Wolf.HCProgram2Thu3;

  /** heating program 2, Friday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Fri1 is Wolf.HCProgram2Fri1;

  /** heating program 2, Friday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Fri2 is Wolf.HCProgram2Fri2;

  /** heating program 2, Friday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Fri3 is Wolf.HCProgram2Fri3;

  /** heating program 2, Saturday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Sat1 is Wolf.HCProgram2Sat1;

  /** heating program 2, Saturday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Sat2 is Wolf.HCProgram2Sat2;

  /** heating program 2, Saturday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Sat3 is Wolf.HCProgram2Sat3;

  /** heating program 2, Sunday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Sun1 is Wolf.HCProgram2Sun1;

  /** heating program 2, Sunday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Sun2 is Wolf.HCProgram2Sun2;

  /** heating program 2, Sunday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Sun3 is Wolf.HCProgram2Sun3;

  // Heating program 3. Answered from the store of the room unit at 35, like heating programs 1
  // and 2: a slot written to 35 was read here within 3 s on 2026-11-22
  // (evidence/room-units-shared-store.md). Read only here, written through 35.w.fs1.

  /** heating program 3, Monday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Mon1 is Wolf.HCProgram3Mon1;

  /** heating program 3, Monday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Mon2 is Wolf.HCProgram3Mon2;

  /** heating program 3, Monday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Mon3 is Wolf.HCProgram3Mon3;

  /** heating program 3, Tuesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Tue1 is Wolf.HCProgram3Tue1;

  /** heating program 3, Tuesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Tue2 is Wolf.HCProgram3Tue2;

  /** heating program 3, Tuesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Tue3 is Wolf.HCProgram3Tue3;

  /** heating program 3, Wednesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Wed1 is Wolf.HCProgram3Wed1;

  /** heating program 3, Wednesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Wed2 is Wolf.HCProgram3Wed2;

  /** heating program 3, Wednesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Wed3 is Wolf.HCProgram3Wed3;

  /** heating program 3, Thursday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Thu1 is Wolf.HCProgram3Thu1;

  /** heating program 3, Thursday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Thu2 is Wolf.HCProgram3Thu2;

  /** heating program 3, Thursday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Thu3 is Wolf.HCProgram3Thu3;

  /** heating program 3, Friday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Fri1 is Wolf.HCProgram3Fri1;

  /** heating program 3, Friday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Fri2 is Wolf.HCProgram3Fri2;

  /** heating program 3, Friday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Fri3 is Wolf.HCProgram3Fri3;

  /** heating program 3, Saturday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Sat1 is Wolf.HCProgram3Sat1;

  /** heating program 3, Saturday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Sat2 is Wolf.HCProgram3Sat2;

  /** heating program 3, Saturday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Sat3 is Wolf.HCProgram3Sat3;

  /** heating program 3, Sunday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Sun1 is Wolf.HCProgram3Sun1;

  /** heating program 3, Sunday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Sun2 is Wolf.HCProgram3Sun2;

  /** heating program 3, Sunday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Sun3 is Wolf.HCProgram3Sun3;

  // Weekly hot-water and circulation programs as stored by the room unit, read side only. Both
  // are answered from the store of the room unit at 35 (shown shared on 2026-11-20,
  // evidence/room-units-shared-store.md, section 4): read only here, written through 35.w.fs1.

  // Hot-water program, as stored in the room unit. Where a system manager prepares the hot
  // water, the program of the manager is the one applied (see 50.w.em1), not this one.

  /** hot-water program stored in the room unit, Monday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "totime 21:00, toenabled Enabled, fromtime 05:00, fromenabled Enabled",
    "50 22 a7 10 17",
    "54 14"
  )
  model DHWProgramMon1 is Wolf.DHWProgramMon1;

  /** hot-water program stored in the room unit, Monday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramMon2 is Wolf.DHWProgramMon2;

  /** hot-water program stored in the room unit, Monday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramMon3 is Wolf.DHWProgramMon3;

  /** hot-water program stored in the room unit, Tuesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "totime 21:00, toenabled Enabled, fromtime 05:00, fromenabled Enabled",
    "50 22 2b 20 17",
    "54 14"
  )
  model DHWProgramTue1 is Wolf.DHWProgramTue1;

  /** hot-water program stored in the room unit, Tuesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramTue2 is Wolf.DHWProgramTue2;

  /** hot-water program stored in the room unit, Tuesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramTue3 is Wolf.DHWProgramTue3;

  /** hot-water program stored in the room unit, Wednesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "totime 21:00, toenabled Enabled, fromtime 05:00, fromenabled Enabled",
    "50 22 9b 30 17",
    "54 14"
  )
  model DHWProgramWed1 is Wolf.DHWProgramWed1;

  /** hot-water program stored in the room unit, Wednesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramWed2 is Wolf.DHWProgramWed2;

  /** hot-water program stored in the room unit, Wednesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramWed3 is Wolf.DHWProgramWed3;

  /** hot-water program stored in the room unit, Thursday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "totime 21:00, toenabled Enabled, fromtime 05:00, fromenabled Enabled",
    "50 22 6f 40 17",
    "54 14"
  )
  model DHWProgramThu1 is Wolf.DHWProgramThu1;

  /** hot-water program stored in the room unit, Thursday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramThu2 is Wolf.DHWProgramThu2;

  /** hot-water program stored in the room unit, Thursday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramThu3 is Wolf.DHWProgramThu3;

  /** hot-water program stored in the room unit, Friday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "totime 21:00, toenabled Enabled, fromtime 05:00, fromenabled Enabled",
    "50 22 df 50 17",
    "54 14"
  )
  model DHWProgramFri1 is Wolf.DHWProgramFri1;

  /** hot-water program stored in the room unit, Friday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramFri2 is Wolf.DHWProgramFri2;

  /** hot-water program stored in the room unit, Friday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramFri3 is Wolf.DHWProgramFri3;

  /** hot-water program stored in the room unit, Saturday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "totime 22:00, toenabled Enabled, fromtime 06:00, fromenabled Enabled",
    "50 22 53 60 17",
    "58 18"
  )
  model DHWProgramSat1 is Wolf.DHWProgramSat1;

  /** hot-water program stored in the room unit, Saturday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramSat2 is Wolf.DHWProgramSat2;

  /** hot-water program stored in the room unit, Saturday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramSat3 is Wolf.DHWProgramSat3;

  /** hot-water program stored in the room unit, Sunday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "totime 22:00, toenabled Enabled, fromtime 06:00, fromenabled Enabled",
    "50 22 e3 70 17",
    "58 18"
  )
  model DHWProgramSun1 is Wolf.DHWProgramSun1;

  /** hot-water program stored in the room unit, Sunday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramSun2 is Wolf.DHWProgramSun2;

  /** hot-water program stored in the room unit, Sunday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramSun3 is Wolf.DHWProgramSun3;

  // Circulation program, as stored in the room unit; see the note on the hot-water program. Shared
  // with 35 the same way: read only here, written through 35.w.fs1.

  /** circulation program stored in the room unit, Monday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "totime 07:00, toenabled Enabled, fromtime 06:00, fromenabled Enabled",
    "50 22 aa 10 1a",
    "1c 18"
  )
  model CircProgramMon1 is Wolf.CircProgramMon1;

  /** circulation program stored in the room unit, Monday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramMon2 is Wolf.CircProgramMon2;

  /** circulation program stored in the room unit, Monday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramMon3 is Wolf.CircProgramMon3;

  /** circulation program stored in the room unit, Tuesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "totime 07:00, toenabled Enabled, fromtime 06:00, fromenabled Enabled",
    "50 22 26 20 1a",
    "1c 18"
  )
  model CircProgramTue1 is Wolf.CircProgramTue1;

  /** circulation program stored in the room unit, Tuesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramTue2 is Wolf.CircProgramTue2;

  /** circulation program stored in the room unit, Tuesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramTue3 is Wolf.CircProgramTue3;

  /** circulation program stored in the room unit, Wednesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "totime 07:00, toenabled Enabled, fromtime 06:00, fromenabled Enabled",
    "50 22 96 30 1a",
    "1c 18"
  )
  model CircProgramWed1 is Wolf.CircProgramWed1;

  /** circulation program stored in the room unit, Wednesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramWed2 is Wolf.CircProgramWed2;

  /** circulation program stored in the room unit, Wednesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramWed3 is Wolf.CircProgramWed3;

  /** circulation program stored in the room unit, Thursday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "totime 07:00, toenabled Enabled, fromtime 06:00, fromenabled Enabled",
    "50 22 62 40 1a",
    "1c 18"
  )
  model CircProgramThu1 is Wolf.CircProgramThu1;

  /** circulation program stored in the room unit, Thursday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramThu2 is Wolf.CircProgramThu2;

  /** circulation program stored in the room unit, Thursday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramThu3 is Wolf.CircProgramThu3;

  /** circulation program stored in the room unit, Friday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "totime 07:00, toenabled Enabled, fromtime 06:00, fromenabled Enabled",
    "50 22 d2 50 1a",
    "1c 18"
  )
  model CircProgramFri1 is Wolf.CircProgramFri1;

  /** circulation program stored in the room unit, Friday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramFri2 is Wolf.CircProgramFri2;

  /** circulation program stored in the room unit, Friday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramFri3 is Wolf.CircProgramFri3;

  /** circulation program stored in the room unit, Saturday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "totime 08:00, toenabled Enabled, fromtime 07:00, fromenabled Enabled",
    "50 22 5e 60 1a",
    "20 1c"
  )
  model CircProgramSat1 is Wolf.CircProgramSat1;

  /** circulation program stored in the room unit, Saturday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramSat2 is Wolf.CircProgramSat2;

  /** circulation program stored in the room unit, Saturday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramSat3 is Wolf.CircProgramSat3;

  /** circulation program stored in the room unit, Sunday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "totime 08:00, toenabled Enabled, fromtime 07:00, fromenabled Enabled",
    "50 22 ee 70 1a",
    "20 1c"
  )
  model CircProgramSun1 is Wolf.CircProgramSun1;

  /** circulation program stored in the room unit, Sunday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramSun2 is Wolf.CircProgramSun2;

  /** circulation program stored in the room unit, Sunday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramSun3 is Wolf.CircProgramSun3;

  // Read only, from the vendor service tool's screens (evidence ebusd-test-session-2026-12-18).

  /** level outside the heating times: frost protection or setback */
  model ReducedOperation is Wolf.ReducedOperation;

  // Remote control WCM-FB at this address (software 26xx, hardware 0000): the hypotheses
  // of the workbench's test channel (batch 5, evidence remote-control-registers), the registers
  // the vendor service tool's remote-control form shows, read with the service 09 02. Each is
  // available only where the scan answer of this address gives hardware 0000: an FS 2.0 room
  // unit answers ff ff and does not take them. Every other message of this file serves both.

  // Read with the service 09 02: target, 09 02, length 03, register low and high byte, 02
  // bytes. The answer is the register's two bytes, as for 50 22.
  @base(0x09, 0x02)
  model svcr {}

  /** flow temperature the heating circuit requests from the heat source; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x02, 0x00, 0x02)
  @inherit(svcr)
  model FbHeatDemandTemp {
    ...fs2.HeatDemandTemp;
  }

  /** outside temperature, mixed; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x1a, 0x0a, 0x02)
  @inherit(svcr)
  model FbOutsideMixedTemp {
    ...fs2.OutsideMixedTemp;
  }

  /** day of the legionella protection; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x01, 0x01, 0x02)
  @inherit(svcr)
  model FbDHWLegionellaDay {
    ...fs2.DHWLegionellaDay;
  }

  /** normal room temperature setpoint; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x05, 0x00, 0x02)
  @inherit(svcr)
  model FbRoomNormalTemp {
    ...fs2.RoomNormalTemp;
  }

  /** setback room temperature setpoint, read only: seen to be the setpoint of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x08, 0x00, 0x02)
  @inherit(svcr)
  model FbRoomSetbackTemp {
    ...fs2.RoomSetbackTemp;
  }

  /** room temperature setpoint of the frost protection, read only: seen to be the setpoint of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x14, 0x0a, 0x02)
  @inherit(svcr)
  model FbRoomFrostProtectionTemp {
    ...fs2.RoomFrostProtectionTemp;
  }

  /** steepness of the heating curve; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x0e, 0x01, 0x02)
  @inherit(svcr)
  model FbGradientCurve {
    ...fs2.GradientCurve;
  }

  /** outside temperature of the summer / winter changeover; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x16, 0x01, 0x02)
  @inherit(svcr)
  model FbSummerWinterChangeOverTemp {
    ...fs2.SummerWinterChangeOverTemp;
  }

  /** maximum flow temperature; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x28, 0x00, 0x02)
  @inherit(svcr)
  model FbSupplyMaxTemp {
    ...fs2.SupplyMaxTemp;
  }

  /** minimum flow temperature; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x2b, 0x01, 0x02)
  @inherit(svcr)
  model FbSupplyMinTemp {
    ...fs2.SupplyMinTemp;
  }

  /** configured hot water setpoint; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x13, 0x00, 0x02)
  @inherit(svcr)
  model FbDHWSetpoint {
    ...fs2.DHWSetpoint;
  }

  /** day of the month on which the holiday period starts; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x1b, 0x01, 0x02)
  @inherit(svcr)
  model FbHolidayStartDay {
    ...fs2.HolidayStartDay;
  }

  /** month in which the holiday period starts; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x1c, 0x01, 0x02)
  @inherit(svcr)
  model FbHolidayStartMonth {
    ...fs2.HolidayStartMonth;
  }

  /** day of the month on which the holiday period ends; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x1e, 0x01, 0x02)
  @inherit(svcr)
  model FbHolidayEndDay {
    ...fs2.HolidayEndDay;
  }

  /** month in which the holiday period ends; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x1f, 0x01, 0x02)
  @inherit(svcr)
  model FbHolidayEndMonth {
    ...fs2.HolidayEndMonth;
  }

  /** heating program 1, Monday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x10, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Mon1 {
    ...fs2.HCProgram1Mon1;
  }

  /** heating program 1, Monday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x11, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Mon2 {
    ...fs2.HCProgram1Mon2;
  }

  /** heating program 1, Monday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x12, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Mon3 {
    ...fs2.HCProgram1Mon3;
  }

  /** heating program 1, Tuesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x20, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Tue1 {
    ...fs2.HCProgram1Tue1;
  }

  /** heating program 1, Tuesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x21, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Tue2 {
    ...fs2.HCProgram1Tue2;
  }

  /** heating program 1, Tuesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x22, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Tue3 {
    ...fs2.HCProgram1Tue3;
  }

  /** heating program 1, Wednesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x30, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Wed1 {
    ...fs2.HCProgram1Wed1;
  }

  /** heating program 1, Wednesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x31, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Wed2 {
    ...fs2.HCProgram1Wed2;
  }

  /** heating program 1, Wednesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x32, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Wed3 {
    ...fs2.HCProgram1Wed3;
  }

  /** heating program 1, Thursday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x40, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Thu1 {
    ...fs2.HCProgram1Thu1;
  }

  /** heating program 1, Thursday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x41, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Thu2 {
    ...fs2.HCProgram1Thu2;
  }

  /** heating program 1, Thursday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x42, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Thu3 {
    ...fs2.HCProgram1Thu3;
  }

  /** heating program 1, Friday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x50, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Fri1 {
    ...fs2.HCProgram1Fri1;
  }

  /** heating program 1, Friday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x51, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Fri2 {
    ...fs2.HCProgram1Fri2;
  }

  /** heating program 1, Friday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x52, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Fri3 {
    ...fs2.HCProgram1Fri3;
  }

  /** heating program 1, Saturday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x60, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Sat1 {
    ...fs2.HCProgram1Sat1;
  }

  /** heating program 1, Saturday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x61, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Sat2 {
    ...fs2.HCProgram1Sat2;
  }

  /** heating program 1, Saturday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x62, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Sat3 {
    ...fs2.HCProgram1Sat3;
  }

  /** heating program 1, Sunday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x70, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Sun1 {
    ...fs2.HCProgram1Sun1;
  }

  /** heating program 1, Sunday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x71, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Sun2 {
    ...fs2.HCProgram1Sun2;
  }

  /** heating program 1, Sunday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x72, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Sun3 {
    ...fs2.HCProgram1Sun3;
  }

  /** heating program 2, Monday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x10, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Mon1 {
    ...fs2.HCProgram2Mon1;
  }

  /** heating program 2, Monday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x11, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Mon2 {
    ...fs2.HCProgram2Mon2;
  }

  /** heating program 2, Monday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x12, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Mon3 {
    ...fs2.HCProgram2Mon3;
  }

  /** heating program 2, Tuesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x20, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Tue1 {
    ...fs2.HCProgram2Tue1;
  }

  /** heating program 2, Tuesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x21, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Tue2 {
    ...fs2.HCProgram2Tue2;
  }

  /** heating program 2, Tuesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x22, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Tue3 {
    ...fs2.HCProgram2Tue3;
  }

  /** heating program 2, Wednesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x30, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Wed1 {
    ...fs2.HCProgram2Wed1;
  }

  /** heating program 2, Wednesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x31, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Wed2 {
    ...fs2.HCProgram2Wed2;
  }

  /** heating program 2, Wednesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x32, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Wed3 {
    ...fs2.HCProgram2Wed3;
  }

  /** heating program 2, Thursday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x40, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Thu1 {
    ...fs2.HCProgram2Thu1;
  }

  /** heating program 2, Thursday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x41, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Thu2 {
    ...fs2.HCProgram2Thu2;
  }

  /** heating program 2, Thursday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x42, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Thu3 {
    ...fs2.HCProgram2Thu3;
  }

  /** heating program 2, Friday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x50, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Fri1 {
    ...fs2.HCProgram2Fri1;
  }

  /** heating program 2, Friday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x51, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Fri2 {
    ...fs2.HCProgram2Fri2;
  }

  /** heating program 2, Friday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x52, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Fri3 {
    ...fs2.HCProgram2Fri3;
  }

  /** heating program 2, Saturday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x60, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Sat1 {
    ...fs2.HCProgram2Sat1;
  }

  /** heating program 2, Saturday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x61, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Sat2 {
    ...fs2.HCProgram2Sat2;
  }

  /** heating program 2, Saturday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x62, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Sat3 {
    ...fs2.HCProgram2Sat3;
  }

  /** heating program 2, Sunday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x70, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Sun1 {
    ...fs2.HCProgram2Sun1;
  }

  /** heating program 2, Sunday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x71, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Sun2 {
    ...fs2.HCProgram2Sun2;
  }

  /** heating program 2, Sunday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x72, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Sun3 {
    ...fs2.HCProgram2Sun3;
  }

  /** heating program 3, Monday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x10, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Mon1 {
    ...fs2.HCProgram3Mon1;
  }

  /** heating program 3, Monday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x11, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Mon2 {
    ...fs2.HCProgram3Mon2;
  }

  /** heating program 3, Monday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x12, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Mon3 {
    ...fs2.HCProgram3Mon3;
  }

  /** heating program 3, Tuesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x20, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Tue1 {
    ...fs2.HCProgram3Tue1;
  }

  /** heating program 3, Tuesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x21, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Tue2 {
    ...fs2.HCProgram3Tue2;
  }

  /** heating program 3, Tuesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x22, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Tue3 {
    ...fs2.HCProgram3Tue3;
  }

  /** heating program 3, Wednesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x30, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Wed1 {
    ...fs2.HCProgram3Wed1;
  }

  /** heating program 3, Wednesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x31, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Wed2 {
    ...fs2.HCProgram3Wed2;
  }

  /** heating program 3, Wednesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x32, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Wed3 {
    ...fs2.HCProgram3Wed3;
  }

  /** heating program 3, Thursday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x40, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Thu1 {
    ...fs2.HCProgram3Thu1;
  }

  /** heating program 3, Thursday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x41, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Thu2 {
    ...fs2.HCProgram3Thu2;
  }

  /** heating program 3, Thursday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x42, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Thu3 {
    ...fs2.HCProgram3Thu3;
  }

  /** heating program 3, Friday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x50, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Fri1 {
    ...fs2.HCProgram3Fri1;
  }

  /** heating program 3, Friday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x51, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Fri2 {
    ...fs2.HCProgram3Fri2;
  }

  /** heating program 3, Friday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x52, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Fri3 {
    ...fs2.HCProgram3Fri3;
  }

  /** heating program 3, Saturday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x60, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Sat1 {
    ...fs2.HCProgram3Sat1;
  }

  /** heating program 3, Saturday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x61, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Sat2 {
    ...fs2.HCProgram3Sat2;
  }

  /** heating program 3, Saturday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x62, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Sat3 {
    ...fs2.HCProgram3Sat3;
  }

  /** heating program 3, Sunday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x70, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Sun1 {
    ...fs2.HCProgram3Sun1;
  }

  /** heating program 3, Sunday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x71, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Sun2 {
    ...fs2.HCProgram3Sun2;
  }

  /** heating program 3, Sunday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x72, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Sun3 {
    ...fs2.HCProgram3Sun3;
  }

  /** hot-water program stored in the room unit, Monday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x10, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramMon1 {
    ...fs2.DHWProgramMon1;
  }

  /** hot-water program stored in the room unit, Monday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x11, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramMon2 {
    ...fs2.DHWProgramMon2;
  }

  /** hot-water program stored in the room unit, Monday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x12, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramMon3 {
    ...fs2.DHWProgramMon3;
  }

  /** hot-water program stored in the room unit, Tuesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x20, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramTue1 {
    ...fs2.DHWProgramTue1;
  }

  /** hot-water program stored in the room unit, Tuesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x21, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramTue2 {
    ...fs2.DHWProgramTue2;
  }

  /** hot-water program stored in the room unit, Tuesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x22, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramTue3 {
    ...fs2.DHWProgramTue3;
  }

  /** hot-water program stored in the room unit, Wednesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x30, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramWed1 {
    ...fs2.DHWProgramWed1;
  }

  /** hot-water program stored in the room unit, Wednesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x31, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramWed2 {
    ...fs2.DHWProgramWed2;
  }

  /** hot-water program stored in the room unit, Wednesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x32, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramWed3 {
    ...fs2.DHWProgramWed3;
  }

  /** hot-water program stored in the room unit, Thursday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x40, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramThu1 {
    ...fs2.DHWProgramThu1;
  }

  /** hot-water program stored in the room unit, Thursday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x41, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramThu2 {
    ...fs2.DHWProgramThu2;
  }

  /** hot-water program stored in the room unit, Thursday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x42, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramThu3 {
    ...fs2.DHWProgramThu3;
  }

  /** hot-water program stored in the room unit, Friday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x50, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramFri1 {
    ...fs2.DHWProgramFri1;
  }

  /** hot-water program stored in the room unit, Friday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x51, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramFri2 {
    ...fs2.DHWProgramFri2;
  }

  /** hot-water program stored in the room unit, Friday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x52, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramFri3 {
    ...fs2.DHWProgramFri3;
  }

  /** hot-water program stored in the room unit, Saturday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x60, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramSat1 {
    ...fs2.DHWProgramSat1;
  }

  /** hot-water program stored in the room unit, Saturday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x61, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramSat2 {
    ...fs2.DHWProgramSat2;
  }

  /** hot-water program stored in the room unit, Saturday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x62, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramSat3 {
    ...fs2.DHWProgramSat3;
  }

  /** hot-water program stored in the room unit, Sunday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x70, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramSun1 {
    ...fs2.DHWProgramSun1;
  }

  /** hot-water program stored in the room unit, Sunday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x71, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramSun2 {
    ...fs2.DHWProgramSun2;
  }

  /** hot-water program stored in the room unit, Sunday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x72, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramSun3 {
    ...fs2.DHWProgramSun3;
  }

  /** circulation program stored in the room unit, Monday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x10, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramMon1 {
    ...fs2.CircProgramMon1;
  }

  /** circulation program stored in the room unit, Monday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x11, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramMon2 {
    ...fs2.CircProgramMon2;
  }

  /** circulation program stored in the room unit, Monday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x12, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramMon3 {
    ...fs2.CircProgramMon3;
  }

  /** circulation program stored in the room unit, Tuesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x20, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramTue1 {
    ...fs2.CircProgramTue1;
  }

  /** circulation program stored in the room unit, Tuesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x21, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramTue2 {
    ...fs2.CircProgramTue2;
  }

  /** circulation program stored in the room unit, Tuesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x22, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramTue3 {
    ...fs2.CircProgramTue3;
  }

  /** circulation program stored in the room unit, Wednesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x30, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramWed1 {
    ...fs2.CircProgramWed1;
  }

  /** circulation program stored in the room unit, Wednesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x31, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramWed2 {
    ...fs2.CircProgramWed2;
  }

  /** circulation program stored in the room unit, Wednesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x32, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramWed3 {
    ...fs2.CircProgramWed3;
  }

  /** circulation program stored in the room unit, Thursday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x40, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramThu1 {
    ...fs2.CircProgramThu1;
  }

  /** circulation program stored in the room unit, Thursday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x41, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramThu2 {
    ...fs2.CircProgramThu2;
  }

  /** circulation program stored in the room unit, Thursday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x42, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramThu3 {
    ...fs2.CircProgramThu3;
  }

  /** circulation program stored in the room unit, Friday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x50, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramFri1 {
    ...fs2.CircProgramFri1;
  }

  /** circulation program stored in the room unit, Friday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x51, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramFri2 {
    ...fs2.CircProgramFri2;
  }

  /** circulation program stored in the room unit, Friday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x52, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramFri3 {
    ...fs2.CircProgramFri3;
  }

  /** circulation program stored in the room unit, Saturday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x60, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramSat1 {
    ...fs2.CircProgramSat1;
  }

  /** circulation program stored in the room unit, Saturday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x61, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramSat2 {
    ...fs2.CircProgramSat2;
  }

  /** circulation program stored in the room unit, Saturday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x62, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramSat3 {
    ...fs2.CircProgramSat3;
  }

  /** circulation program stored in the room unit, Sunday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x70, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramSun1 {
    ...fs2.CircProgramSun1;
  }

  /** circulation program stored in the room unit, Sunday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x71, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramSun2 {
    ...fs2.CircProgramSun2;
  }

  /** circulation program stored in the room unit, Sunday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @condition(Id.Id.hw, "0")
  @auth("NOT_YET_CONFIRMED")
  @ext(0x72, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramSun3 {
    ...fs2.CircProgramSun3;
  }
}
