import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";
import "./hypotheses_inc.tsp";
import "./75.w.fs2.tsp";

using Ebus;
using Ebus.Num;

namespace Wolf;

// Remote control WCM-FB at the address of room unit #2 (software 26xx, hardware 0000). Every
// Weishaupt device scans with identification W, and the remote control and the FS 2.0 room unit
// differ in software and hardware only, so without this file ebusd loads 75.w.fs2 for it.
// HW0000 in the file name keeps the FS 2.0 units on 75.w.fs2: they answer hardware ff ff, which
// ebusd reads as 65535, a number no file name can carry. Of two files that match, ebusd takes
// the longer name.
// First every message of 75.w.fs2, unchanged: a remote control keeps what it had. Then the
// hypotheses (hypotheses/test-channel.toml of the workbench, batch 5, one record per message for
// fs1 and fs2): the registers the vendor service tool's remote-control form shows with the type
// and factor of the room unit, read with the service 09 02 (address and length), which a
// third-party record says the 26xx units answer instead of 50 22. Each is named Fb<name>, read
// only, at the level NOT_YET_CONFIRMED: hidden from a client without that level. No remote control
// was read: no answer of one is on record. The circuit stays fs2; the namespace has its own name
// because TypeSpec merges namespaces of one name, and no @zz, so that the circuit and the address
// come from the file name. Evidence: remote-control-registers.
namespace fs2_HW0000 {
  /** function of input H1 of the room unit; hypothesis, not established */
  model InputH1Function is fs2.InputH1Function;

  /** delay WTC of the vendor form, in seconds; hypothesis, not established */
  model WTCDelay is fs2.WTCDelay;

  /** screed drying function; hypothesis, not established */
  model ScreedDryingFunction is fs2.ScreedDryingFunction;

  /** switch-on advance, raw value divided by 5 as the vendor form scales it, 0 = off; unit not on the form; hypothesis, not established */
  model SwitchOnAdvance is fs2.SwitchOnAdvance;

  /** heat demand of the room unit, sent to master 0xf1 (the cascade manager where one is fitted) */
  model PowerDemand is fs2.PowerDemand;

  /** flow temperature the heating circuit requests from the heat source */
  model HeatDemandTemp is fs2.HeatDemandTemp;

  /** flow setpoint of the heating circuit */
  model SupplyHCSetTemp is fs2.SupplyHCSetTemp;

  /** outside temperature */
  model OutsideTemp is fs2.OutsideTemp;

  /** outside temperature, weighted over time */
  model OutsideWeightedTemp is fs2.OutsideWeightedTemp;

  /** room temperature */
  model RoomTemp is fs2.RoomTemp;

  /** room setpoint in effect */
  model RoomSetpointTemp is fs2.RoomSetpointTemp;

  /** outside temperature, mixed */
  model OutsideMixedTemp is fs2.OutsideMixedTemp;

  /** heating circuit type, read only */
  model HeatingCircuitType is fs2.HeatingCircuitType;

  /** operating mode */
  model OperatingMode is fs2.OperatingMode;

  /** software version, major part */
  model VersionMajor is fs2.VersionMajor;

  /** software version, minor part */
  model VersionMinor is fs2.VersionMinor;

  /** priority of the hot water loading over the heating circuit */
  model DHWLoadingPriority is fs2.DHWLoadingPriority;

  /** reduced hot-water setpoint */
  model DHWSetbackTemp is fs2.DHWSetbackTemp;

  /** maximum hot-water temperature */
  model DHWMaxTemp is fs2.DHWMaxTemp;

  /** day of the legionella protection */
  model DHWLegionellaDay is fs2.DHWLegionellaDay;

  /** running time of the circulation pump during the legionella protection */
  model LegionellaCirculationTime is fs2.LegionellaCirculationTime;

  /** hot water setpoint of the legionella protection */
  model LegionellaSetpoint is fs2.LegionellaSetpoint;

  /** day of the start of summer time */
  model SummerTimeStartDay is fs2.SummerTimeStartDay;

  /** month of the start of summer time */
  model SummerTimeStartMonth is fs2.SummerTimeStartMonth;

  /** day of the end of summer time */
  model SummerTimeEndDay is fs2.SummerTimeEndDay;

  /** month of the end of summer time */
  model SummerTimeEndMonth is fs2.SummerTimeEndMonth;

  /** clock of the room unit, day of the month */
  model SystemDay is fs2.SystemDay;

  /** clock of the room unit, month */
  model SystemMonth is fs2.SystemMonth;

  /** clock of the room unit, year on two digits */
  model SystemYear is fs2.SystemYear;

  /** clock of the room unit, hour */
  model SystemHour is fs2.SystemHour;

  /** clock of the room unit, minute */
  model SystemMinute is fs2.SystemMinute;

  /** selected fault-log entry (0 = most recent) */
  model HistorySelector is fs2.HistorySelector;

  /** fault code of the selected entry */
  model ErrorCode is fs2.ErrorCode;

  /** fault type of the selected entry */
  model ErrorType is fs2.ErrorType;

  /** device that raised the selected entry */
  model ErrorDevice is fs2.ErrorDevice;

  /** fault minute */
  model ErrorMinute is fs2.ErrorMinute;

  /** fault hour */
  model ErrorHour is fs2.ErrorHour;

  /** fault day of the month */
  model ErrorDay is fs2.ErrorDay;

  /** fault month */
  model ErrorMonth is fs2.ErrorMonth;

  /** fault year */
  model ErrorYear is fs2.ErrorYear;

  /** normal room temperature setpoint */
  model RoomNormalTemp is fs2.RoomNormalTemp;

  /** setback room temperature setpoint, read only: seen to be the setpoint of room unit 1, written through 35.w.fs1 */
  model RoomSetbackTemp is fs2.RoomSetbackTemp;

  /** room temperature setpoint of the frost protection, read only: seen to be the setpoint of room unit 1, written through 35.w.fs1 */
  model RoomFrostProtectionTemp is fs2.RoomFrostProtectionTemp;

  /** steepness of the heating curve */
  model GradientCurve is fs2.GradientCurve;

  /** outside temperature of the summer / winter changeover */
  model SummerWinterChangeOverTemp is fs2.SummerWinterChangeOverTemp;

  /** maximum flow temperature */
  model SupplyMaxTemp is fs2.SupplyMaxTemp;

  /** minimum flow temperature */
  model SupplyMinTemp is fs2.SupplyMinTemp;

  /** configured hot water setpoint */
  model DHWSetpoint is fs2.DHWSetpoint;

  /** boiler boost offset: added to the flow setpoint for the demand to the heat source */
  model BoilerMCBoostTemp is fs2.BoilerMCBoostTemp;

  /** temperature level during a holiday period */
  model HolidayTempLevel is fs2.HolidayTempLevel;

  /** control variation of the heating circuit (parameter 315) */
  model ControlVariation is fs2.ControlVariation;

  /** day of the month on which the holiday period starts */
  model HolidayStartDay is fs2.HolidayStartDay;

  /** month in which the holiday period starts */
  model HolidayStartMonth is fs2.HolidayStartMonth;

  /** year of the start date of the holiday period, two digits; 0 = no period */
  model HolidayStartYear is fs2.HolidayStartYear;

  /** holiday start date, three registers read in one telegram, distributed to day/month/year */
  @crc(0x5c, 0x1b, 0x01, 0x1c, 0x01, 0x1d, 0x01)
  @inherit(crcr)
  model HolidayStart {
    @fills(HolidayStartDay)
    day: UIN;

    @fills(HolidayStartMonth)
    month: UIN;

    @fills(HolidayStartYear)
    year: UIN;
  }

  /** day of the month on which the holiday period ends */
  model HolidayEndDay is fs2.HolidayEndDay;

  /** month in which the holiday period ends */
  model HolidayEndMonth is fs2.HolidayEndMonth;

  /** year of the end date of the holiday period, two digits; 0 = no period */
  model HolidayEndYear is fs2.HolidayEndYear;

  /** holiday end date, three registers read in one telegram, distributed to day/month/year */
  @crc(0x5c, 0x1e, 0x01, 0x1f, 0x01, 0x20, 0x01)
  @inherit(crcr)
  model HolidayEnd {
    @fills(HolidayEndDay)
    day: UIN;

    @fills(HolidayEndMonth)
    month: UIN;

    @fills(HolidayEndYear)
    year: UIN;
  }

  /** lead time of the optimised switch-on, in minutes (steps of 15); 0 = off */
  model SwitchOnRuntime is fs2.SwitchOnRuntime;

  /** outside temperature below which the frost protection starts; 1.0 = off */
  model FrostProtectionLimitTemp is fs2.FrostProtectionLimitTemp;

  /** heating program 1, Monday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Mon1 is fs2.HCProgram1Mon1;

  /** heating program 1, Monday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Mon2 is fs2.HCProgram1Mon2;

  /** heating program 1, Monday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Mon3 is fs2.HCProgram1Mon3;

  /** heating program 1, Tuesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Tue1 is fs2.HCProgram1Tue1;

  /** heating program 1, Tuesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Tue2 is fs2.HCProgram1Tue2;

  /** heating program 1, Tuesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Tue3 is fs2.HCProgram1Tue3;

  /** heating program 1, Wednesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Wed1 is fs2.HCProgram1Wed1;

  /** heating program 1, Wednesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Wed2 is fs2.HCProgram1Wed2;

  /** heating program 1, Wednesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Wed3 is fs2.HCProgram1Wed3;

  /** heating program 1, Thursday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Thu1 is fs2.HCProgram1Thu1;

  /** heating program 1, Thursday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Thu2 is fs2.HCProgram1Thu2;

  /** heating program 1, Thursday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Thu3 is fs2.HCProgram1Thu3;

  /** heating program 1, Friday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Fri1 is fs2.HCProgram1Fri1;

  /** heating program 1, Friday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Fri2 is fs2.HCProgram1Fri2;

  /** heating program 1, Friday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Fri3 is fs2.HCProgram1Fri3;

  /** heating program 1, Saturday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Sat1 is fs2.HCProgram1Sat1;

  /** heating program 1, Saturday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Sat2 is fs2.HCProgram1Sat2;

  /** heating program 1, Saturday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Sat3 is fs2.HCProgram1Sat3;

  /** heating program 1, Sunday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Sun1 is fs2.HCProgram1Sun1;

  /** heating program 1, Sunday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Sun2 is fs2.HCProgram1Sun2;

  /** heating program 1, Sunday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Sun3 is fs2.HCProgram1Sun3;

  /** heating program 2, Monday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Mon1 is fs2.HCProgram2Mon1;

  /** heating program 2, Monday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Mon2 is fs2.HCProgram2Mon2;

  /** heating program 2, Monday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Mon3 is fs2.HCProgram2Mon3;

  /** heating program 2, Tuesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Tue1 is fs2.HCProgram2Tue1;

  /** heating program 2, Tuesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Tue2 is fs2.HCProgram2Tue2;

  /** heating program 2, Tuesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Tue3 is fs2.HCProgram2Tue3;

  /** heating program 2, Wednesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Wed1 is fs2.HCProgram2Wed1;

  /** heating program 2, Wednesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Wed2 is fs2.HCProgram2Wed2;

  /** heating program 2, Wednesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Wed3 is fs2.HCProgram2Wed3;

  /** heating program 2, Thursday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Thu1 is fs2.HCProgram2Thu1;

  /** heating program 2, Thursday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Thu2 is fs2.HCProgram2Thu2;

  /** heating program 2, Thursday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Thu3 is fs2.HCProgram2Thu3;

  /** heating program 2, Friday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Fri1 is fs2.HCProgram2Fri1;

  /** heating program 2, Friday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Fri2 is fs2.HCProgram2Fri2;

  /** heating program 2, Friday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Fri3 is fs2.HCProgram2Fri3;

  /** heating program 2, Saturday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Sat1 is fs2.HCProgram2Sat1;

  /** heating program 2, Saturday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Sat2 is fs2.HCProgram2Sat2;

  /** heating program 2, Saturday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Sat3 is fs2.HCProgram2Sat3;

  /** heating program 2, Sunday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Sun1 is fs2.HCProgram2Sun1;

  /** heating program 2, Sunday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Sun2 is fs2.HCProgram2Sun2;

  /** heating program 2, Sunday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Sun3 is fs2.HCProgram2Sun3;

  /** heating program 3, Monday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Mon1 is fs2.HCProgram3Mon1;

  /** heating program 3, Monday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Mon2 is fs2.HCProgram3Mon2;

  /** heating program 3, Monday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Mon3 is fs2.HCProgram3Mon3;

  /** heating program 3, Tuesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Tue1 is fs2.HCProgram3Tue1;

  /** heating program 3, Tuesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Tue2 is fs2.HCProgram3Tue2;

  /** heating program 3, Tuesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Tue3 is fs2.HCProgram3Tue3;

  /** heating program 3, Wednesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Wed1 is fs2.HCProgram3Wed1;

  /** heating program 3, Wednesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Wed2 is fs2.HCProgram3Wed2;

  /** heating program 3, Wednesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Wed3 is fs2.HCProgram3Wed3;

  /** heating program 3, Thursday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Thu1 is fs2.HCProgram3Thu1;

  /** heating program 3, Thursday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Thu2 is fs2.HCProgram3Thu2;

  /** heating program 3, Thursday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Thu3 is fs2.HCProgram3Thu3;

  /** heating program 3, Friday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Fri1 is fs2.HCProgram3Fri1;

  /** heating program 3, Friday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Fri2 is fs2.HCProgram3Fri2;

  /** heating program 3, Friday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Fri3 is fs2.HCProgram3Fri3;

  /** heating program 3, Saturday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Sat1 is fs2.HCProgram3Sat1;

  /** heating program 3, Saturday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Sat2 is fs2.HCProgram3Sat2;

  /** heating program 3, Saturday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Sat3 is fs2.HCProgram3Sat3;

  /** heating program 3, Sunday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Sun1 is fs2.HCProgram3Sun1;

  /** heating program 3, Sunday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Sun2 is fs2.HCProgram3Sun2;

  /** heating program 3, Sunday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Sun3 is fs2.HCProgram3Sun3;

  /** hot-water program stored in the room unit, Monday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramMon1 is fs2.DHWProgramMon1;

  /** hot-water program stored in the room unit, Monday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramMon2 is fs2.DHWProgramMon2;

  /** hot-water program stored in the room unit, Monday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramMon3 is fs2.DHWProgramMon3;

  /** hot-water program stored in the room unit, Tuesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramTue1 is fs2.DHWProgramTue1;

  /** hot-water program stored in the room unit, Tuesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramTue2 is fs2.DHWProgramTue2;

  /** hot-water program stored in the room unit, Tuesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramTue3 is fs2.DHWProgramTue3;

  /** hot-water program stored in the room unit, Wednesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramWed1 is fs2.DHWProgramWed1;

  /** hot-water program stored in the room unit, Wednesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramWed2 is fs2.DHWProgramWed2;

  /** hot-water program stored in the room unit, Wednesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramWed3 is fs2.DHWProgramWed3;

  /** hot-water program stored in the room unit, Thursday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramThu1 is fs2.DHWProgramThu1;

  /** hot-water program stored in the room unit, Thursday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramThu2 is fs2.DHWProgramThu2;

  /** hot-water program stored in the room unit, Thursday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramThu3 is fs2.DHWProgramThu3;

  /** hot-water program stored in the room unit, Friday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramFri1 is fs2.DHWProgramFri1;

  /** hot-water program stored in the room unit, Friday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramFri2 is fs2.DHWProgramFri2;

  /** hot-water program stored in the room unit, Friday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramFri3 is fs2.DHWProgramFri3;

  /** hot-water program stored in the room unit, Saturday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramSat1 is fs2.DHWProgramSat1;

  /** hot-water program stored in the room unit, Saturday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramSat2 is fs2.DHWProgramSat2;

  /** hot-water program stored in the room unit, Saturday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramSat3 is fs2.DHWProgramSat3;

  /** hot-water program stored in the room unit, Sunday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramSun1 is fs2.DHWProgramSun1;

  /** hot-water program stored in the room unit, Sunday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramSun2 is fs2.DHWProgramSun2;

  /** hot-water program stored in the room unit, Sunday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramSun3 is fs2.DHWProgramSun3;

  /** circulation program stored in the room unit, Monday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramMon1 is fs2.CircProgramMon1;

  /** circulation program stored in the room unit, Monday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramMon2 is fs2.CircProgramMon2;

  /** circulation program stored in the room unit, Monday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramMon3 is fs2.CircProgramMon3;

  /** circulation program stored in the room unit, Tuesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramTue1 is fs2.CircProgramTue1;

  /** circulation program stored in the room unit, Tuesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramTue2 is fs2.CircProgramTue2;

  /** circulation program stored in the room unit, Tuesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramTue3 is fs2.CircProgramTue3;

  /** circulation program stored in the room unit, Wednesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramWed1 is fs2.CircProgramWed1;

  /** circulation program stored in the room unit, Wednesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramWed2 is fs2.CircProgramWed2;

  /** circulation program stored in the room unit, Wednesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramWed3 is fs2.CircProgramWed3;

  /** circulation program stored in the room unit, Thursday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramThu1 is fs2.CircProgramThu1;

  /** circulation program stored in the room unit, Thursday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramThu2 is fs2.CircProgramThu2;

  /** circulation program stored in the room unit, Thursday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramThu3 is fs2.CircProgramThu3;

  /** circulation program stored in the room unit, Friday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramFri1 is fs2.CircProgramFri1;

  /** circulation program stored in the room unit, Friday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramFri2 is fs2.CircProgramFri2;

  /** circulation program stored in the room unit, Friday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramFri3 is fs2.CircProgramFri3;

  /** circulation program stored in the room unit, Saturday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramSat1 is fs2.CircProgramSat1;

  /** circulation program stored in the room unit, Saturday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramSat2 is fs2.CircProgramSat2;

  /** circulation program stored in the room unit, Saturday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramSat3 is fs2.CircProgramSat3;

  /** circulation program stored in the room unit, Sunday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramSun1 is fs2.CircProgramSun1;

  /** circulation program stored in the room unit, Sunday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramSun2 is fs2.CircProgramSun2;

  /** circulation program stored in the room unit, Sunday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramSun3 is fs2.CircProgramSun3;

  /** level outside the heating times: frost protection or setback */
  model ReducedOperation is fs2.ReducedOperation;

  // Read with the service 09 02: target, 09 02, length 03, register low and high byte, 02
  // bytes. The answer is the register's two bytes, as for 50 22.
  @base(0x09, 0x02)
  model svcr {}

  /** flow temperature the heating circuit requests from the heat source; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x02, 0x00, 0x02)
  @inherit(svcr)
  model FbHeatDemandTemp {
    ...fs2.HeatDemandTemp;
  }

  /** outside temperature, mixed; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x1a, 0x0a, 0x02)
  @inherit(svcr)
  model FbOutsideMixedTemp {
    ...fs2.OutsideMixedTemp;
  }

  /** day of the legionella protection; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x01, 0x01, 0x02)
  @inherit(svcr)
  model FbDHWLegionellaDay {
    ...fs2.DHWLegionellaDay;
  }

  /** normal room temperature setpoint; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x05, 0x00, 0x02)
  @inherit(svcr)
  model FbRoomNormalTemp {
    ...fs2.RoomNormalTemp;
  }

  /** setback room temperature setpoint, read only: seen to be the setpoint of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x08, 0x00, 0x02)
  @inherit(svcr)
  model FbRoomSetbackTemp {
    ...fs2.RoomSetbackTemp;
  }

  /** room temperature setpoint of the frost protection, read only: seen to be the setpoint of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x14, 0x0a, 0x02)
  @inherit(svcr)
  model FbRoomFrostProtectionTemp {
    ...fs2.RoomFrostProtectionTemp;
  }

  /** steepness of the heating curve; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x0e, 0x01, 0x02)
  @inherit(svcr)
  model FbGradientCurve {
    ...fs2.GradientCurve;
  }

  /** outside temperature of the summer / winter changeover; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x16, 0x01, 0x02)
  @inherit(svcr)
  model FbSummerWinterChangeOverTemp {
    ...fs2.SummerWinterChangeOverTemp;
  }

  /** maximum flow temperature; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x28, 0x00, 0x02)
  @inherit(svcr)
  model FbSupplyMaxTemp {
    ...fs2.SupplyMaxTemp;
  }

  /** minimum flow temperature; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x2b, 0x01, 0x02)
  @inherit(svcr)
  model FbSupplyMinTemp {
    ...fs2.SupplyMinTemp;
  }

  /** configured hot water setpoint; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x13, 0x00, 0x02)
  @inherit(svcr)
  model FbDHWSetpoint {
    ...fs2.DHWSetpoint;
  }

  /** day of the month on which the holiday period starts; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x1b, 0x01, 0x02)
  @inherit(svcr)
  model FbHolidayStartDay {
    ...fs2.HolidayStartDay;
  }

  /** month in which the holiday period starts; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x1c, 0x01, 0x02)
  @inherit(svcr)
  model FbHolidayStartMonth {
    ...fs2.HolidayStartMonth;
  }

  /** day of the month on which the holiday period ends; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x1e, 0x01, 0x02)
  @inherit(svcr)
  model FbHolidayEndDay {
    ...fs2.HolidayEndDay;
  }

  /** month in which the holiday period ends; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x1f, 0x01, 0x02)
  @inherit(svcr)
  model FbHolidayEndMonth {
    ...fs2.HolidayEndMonth;
  }

  /** heating program 1, Monday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x10, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Mon1 {
    ...fs2.HCProgram1Mon1;
  }

  /** heating program 1, Monday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x11, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Mon2 {
    ...fs2.HCProgram1Mon2;
  }

  /** heating program 1, Monday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x12, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Mon3 {
    ...fs2.HCProgram1Mon3;
  }

  /** heating program 1, Tuesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x20, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Tue1 {
    ...fs2.HCProgram1Tue1;
  }

  /** heating program 1, Tuesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x21, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Tue2 {
    ...fs2.HCProgram1Tue2;
  }

  /** heating program 1, Tuesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x22, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Tue3 {
    ...fs2.HCProgram1Tue3;
  }

  /** heating program 1, Wednesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x30, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Wed1 {
    ...fs2.HCProgram1Wed1;
  }

  /** heating program 1, Wednesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x31, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Wed2 {
    ...fs2.HCProgram1Wed2;
  }

  /** heating program 1, Wednesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x32, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Wed3 {
    ...fs2.HCProgram1Wed3;
  }

  /** heating program 1, Thursday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x40, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Thu1 {
    ...fs2.HCProgram1Thu1;
  }

  /** heating program 1, Thursday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x41, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Thu2 {
    ...fs2.HCProgram1Thu2;
  }

  /** heating program 1, Thursday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x42, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Thu3 {
    ...fs2.HCProgram1Thu3;
  }

  /** heating program 1, Friday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x50, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Fri1 {
    ...fs2.HCProgram1Fri1;
  }

  /** heating program 1, Friday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x51, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Fri2 {
    ...fs2.HCProgram1Fri2;
  }

  /** heating program 1, Friday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x52, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Fri3 {
    ...fs2.HCProgram1Fri3;
  }

  /** heating program 1, Saturday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x60, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Sat1 {
    ...fs2.HCProgram1Sat1;
  }

  /** heating program 1, Saturday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x61, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Sat2 {
    ...fs2.HCProgram1Sat2;
  }

  /** heating program 1, Saturday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x62, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Sat3 {
    ...fs2.HCProgram1Sat3;
  }

  /** heating program 1, Sunday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x70, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Sun1 {
    ...fs2.HCProgram1Sun1;
  }

  /** heating program 1, Sunday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x71, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Sun2 {
    ...fs2.HCProgram1Sun2;
  }

  /** heating program 1, Sunday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x72, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Sun3 {
    ...fs2.HCProgram1Sun3;
  }

  /** heating program 2, Monday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x10, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Mon1 {
    ...fs2.HCProgram2Mon1;
  }

  /** heating program 2, Monday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x11, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Mon2 {
    ...fs2.HCProgram2Mon2;
  }

  /** heating program 2, Monday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x12, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Mon3 {
    ...fs2.HCProgram2Mon3;
  }

  /** heating program 2, Tuesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x20, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Tue1 {
    ...fs2.HCProgram2Tue1;
  }

  /** heating program 2, Tuesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x21, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Tue2 {
    ...fs2.HCProgram2Tue2;
  }

  /** heating program 2, Tuesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x22, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Tue3 {
    ...fs2.HCProgram2Tue3;
  }

  /** heating program 2, Wednesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x30, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Wed1 {
    ...fs2.HCProgram2Wed1;
  }

  /** heating program 2, Wednesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x31, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Wed2 {
    ...fs2.HCProgram2Wed2;
  }

  /** heating program 2, Wednesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x32, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Wed3 {
    ...fs2.HCProgram2Wed3;
  }

  /** heating program 2, Thursday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x40, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Thu1 {
    ...fs2.HCProgram2Thu1;
  }

  /** heating program 2, Thursday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x41, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Thu2 {
    ...fs2.HCProgram2Thu2;
  }

  /** heating program 2, Thursday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x42, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Thu3 {
    ...fs2.HCProgram2Thu3;
  }

  /** heating program 2, Friday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x50, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Fri1 {
    ...fs2.HCProgram2Fri1;
  }

  /** heating program 2, Friday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x51, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Fri2 {
    ...fs2.HCProgram2Fri2;
  }

  /** heating program 2, Friday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x52, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Fri3 {
    ...fs2.HCProgram2Fri3;
  }

  /** heating program 2, Saturday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x60, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Sat1 {
    ...fs2.HCProgram2Sat1;
  }

  /** heating program 2, Saturday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x61, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Sat2 {
    ...fs2.HCProgram2Sat2;
  }

  /** heating program 2, Saturday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x62, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Sat3 {
    ...fs2.HCProgram2Sat3;
  }

  /** heating program 2, Sunday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x70, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Sun1 {
    ...fs2.HCProgram2Sun1;
  }

  /** heating program 2, Sunday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x71, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Sun2 {
    ...fs2.HCProgram2Sun2;
  }

  /** heating program 2, Sunday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x72, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Sun3 {
    ...fs2.HCProgram2Sun3;
  }

  /** heating program 3, Monday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x10, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Mon1 {
    ...fs2.HCProgram3Mon1;
  }

  /** heating program 3, Monday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x11, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Mon2 {
    ...fs2.HCProgram3Mon2;
  }

  /** heating program 3, Monday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x12, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Mon3 {
    ...fs2.HCProgram3Mon3;
  }

  /** heating program 3, Tuesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x20, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Tue1 {
    ...fs2.HCProgram3Tue1;
  }

  /** heating program 3, Tuesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x21, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Tue2 {
    ...fs2.HCProgram3Tue2;
  }

  /** heating program 3, Tuesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x22, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Tue3 {
    ...fs2.HCProgram3Tue3;
  }

  /** heating program 3, Wednesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x30, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Wed1 {
    ...fs2.HCProgram3Wed1;
  }

  /** heating program 3, Wednesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x31, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Wed2 {
    ...fs2.HCProgram3Wed2;
  }

  /** heating program 3, Wednesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x32, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Wed3 {
    ...fs2.HCProgram3Wed3;
  }

  /** heating program 3, Thursday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x40, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Thu1 {
    ...fs2.HCProgram3Thu1;
  }

  /** heating program 3, Thursday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x41, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Thu2 {
    ...fs2.HCProgram3Thu2;
  }

  /** heating program 3, Thursday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x42, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Thu3 {
    ...fs2.HCProgram3Thu3;
  }

  /** heating program 3, Friday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x50, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Fri1 {
    ...fs2.HCProgram3Fri1;
  }

  /** heating program 3, Friday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x51, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Fri2 {
    ...fs2.HCProgram3Fri2;
  }

  /** heating program 3, Friday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x52, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Fri3 {
    ...fs2.HCProgram3Fri3;
  }

  /** heating program 3, Saturday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x60, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Sat1 {
    ...fs2.HCProgram3Sat1;
  }

  /** heating program 3, Saturday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x61, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Sat2 {
    ...fs2.HCProgram3Sat2;
  }

  /** heating program 3, Saturday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x62, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Sat3 {
    ...fs2.HCProgram3Sat3;
  }

  /** heating program 3, Sunday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x70, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Sun1 {
    ...fs2.HCProgram3Sun1;
  }

  /** heating program 3, Sunday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x71, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Sun2 {
    ...fs2.HCProgram3Sun2;
  }

  /** heating program 3, Sunday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x72, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Sun3 {
    ...fs2.HCProgram3Sun3;
  }

  /** hot-water program stored in the room unit, Monday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x10, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramMon1 {
    ...fs2.DHWProgramMon1;
  }

  /** hot-water program stored in the room unit, Monday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x11, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramMon2 {
    ...fs2.DHWProgramMon2;
  }

  /** hot-water program stored in the room unit, Monday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x12, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramMon3 {
    ...fs2.DHWProgramMon3;
  }

  /** hot-water program stored in the room unit, Tuesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x20, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramTue1 {
    ...fs2.DHWProgramTue1;
  }

  /** hot-water program stored in the room unit, Tuesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x21, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramTue2 {
    ...fs2.DHWProgramTue2;
  }

  /** hot-water program stored in the room unit, Tuesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x22, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramTue3 {
    ...fs2.DHWProgramTue3;
  }

  /** hot-water program stored in the room unit, Wednesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x30, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramWed1 {
    ...fs2.DHWProgramWed1;
  }

  /** hot-water program stored in the room unit, Wednesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x31, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramWed2 {
    ...fs2.DHWProgramWed2;
  }

  /** hot-water program stored in the room unit, Wednesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x32, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramWed3 {
    ...fs2.DHWProgramWed3;
  }

  /** hot-water program stored in the room unit, Thursday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x40, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramThu1 {
    ...fs2.DHWProgramThu1;
  }

  /** hot-water program stored in the room unit, Thursday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x41, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramThu2 {
    ...fs2.DHWProgramThu2;
  }

  /** hot-water program stored in the room unit, Thursday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x42, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramThu3 {
    ...fs2.DHWProgramThu3;
  }

  /** hot-water program stored in the room unit, Friday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x50, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramFri1 {
    ...fs2.DHWProgramFri1;
  }

  /** hot-water program stored in the room unit, Friday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x51, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramFri2 {
    ...fs2.DHWProgramFri2;
  }

  /** hot-water program stored in the room unit, Friday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x52, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramFri3 {
    ...fs2.DHWProgramFri3;
  }

  /** hot-water program stored in the room unit, Saturday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x60, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramSat1 {
    ...fs2.DHWProgramSat1;
  }

  /** hot-water program stored in the room unit, Saturday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x61, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramSat2 {
    ...fs2.DHWProgramSat2;
  }

  /** hot-water program stored in the room unit, Saturday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x62, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramSat3 {
    ...fs2.DHWProgramSat3;
  }

  /** hot-water program stored in the room unit, Sunday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x70, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramSun1 {
    ...fs2.DHWProgramSun1;
  }

  /** hot-water program stored in the room unit, Sunday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x71, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramSun2 {
    ...fs2.DHWProgramSun2;
  }

  /** hot-water program stored in the room unit, Sunday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x72, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramSun3 {
    ...fs2.DHWProgramSun3;
  }

  /** circulation program stored in the room unit, Monday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x10, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramMon1 {
    ...fs2.CircProgramMon1;
  }

  /** circulation program stored in the room unit, Monday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x11, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramMon2 {
    ...fs2.CircProgramMon2;
  }

  /** circulation program stored in the room unit, Monday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x12, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramMon3 {
    ...fs2.CircProgramMon3;
  }

  /** circulation program stored in the room unit, Tuesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x20, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramTue1 {
    ...fs2.CircProgramTue1;
  }

  /** circulation program stored in the room unit, Tuesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x21, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramTue2 {
    ...fs2.CircProgramTue2;
  }

  /** circulation program stored in the room unit, Tuesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x22, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramTue3 {
    ...fs2.CircProgramTue3;
  }

  /** circulation program stored in the room unit, Wednesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x30, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramWed1 {
    ...fs2.CircProgramWed1;
  }

  /** circulation program stored in the room unit, Wednesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x31, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramWed2 {
    ...fs2.CircProgramWed2;
  }

  /** circulation program stored in the room unit, Wednesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x32, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramWed3 {
    ...fs2.CircProgramWed3;
  }

  /** circulation program stored in the room unit, Thursday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x40, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramThu1 {
    ...fs2.CircProgramThu1;
  }

  /** circulation program stored in the room unit, Thursday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x41, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramThu2 {
    ...fs2.CircProgramThu2;
  }

  /** circulation program stored in the room unit, Thursday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x42, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramThu3 {
    ...fs2.CircProgramThu3;
  }

  /** circulation program stored in the room unit, Friday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x50, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramFri1 {
    ...fs2.CircProgramFri1;
  }

  /** circulation program stored in the room unit, Friday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x51, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramFri2 {
    ...fs2.CircProgramFri2;
  }

  /** circulation program stored in the room unit, Friday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x52, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramFri3 {
    ...fs2.CircProgramFri3;
  }

  /** circulation program stored in the room unit, Saturday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x60, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramSat1 {
    ...fs2.CircProgramSat1;
  }

  /** circulation program stored in the room unit, Saturday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x61, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramSat2 {
    ...fs2.CircProgramSat2;
  }

  /** circulation program stored in the room unit, Saturday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x62, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramSat3 {
    ...fs2.CircProgramSat3;
  }

  /** circulation program stored in the room unit, Sunday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x70, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramSun1 {
    ...fs2.CircProgramSun1;
  }

  /** circulation program stored in the room unit, Sunday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x71, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramSun2 {
    ...fs2.CircProgramSun2;
  }

  /** circulation program stored in the room unit, Sunday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x72, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramSun3 {
    ...fs2.CircProgramSun3;
  }
}
