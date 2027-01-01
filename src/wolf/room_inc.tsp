import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";
import "./hypotheses_inc.tsp";

using Ebus;
using Ebus.Num;
using Ebus.Dtm;
using Ebus.Str;

namespace Wolf;

// The room units of heating circuits 1 to 8 (35, 75, f5, 1c, 3c, 7c, fc, 24), written once. Each circuit file picks its
// parts in a union: what differs between the units is the choice of parts, and the few messages left
// in the circuit file. The parts are copied into the CSV of each circuit.

// Read side of the heating circuit that a heating module answers too, at the address of a room unit it does
// not have (1c, wtc60-sw1200-third-party-log). Same on every circuit.
namespace Room_circuit_inc {
  /** flow setpoint of the heating circuit */
  @Ebus.example("value 42.3", "50 22 2c 04 00", "a7 01")
  @Ebus.example("value 43.0", "50 22 2c 04 00", "ae 01")
  @Ebus.example("value 43.8", "50 22 2c 04 00", "b6 01")
  model SupplyHCSetTemp is Wolf.SupplyHCSetTemp;

  /** room setpoint in effect */
  @Ebus.example("value 8.0", "50 22 08 12 00", "50 00")
  @Ebus.example("value 14.0", "50 22 08 12 00", "8c 00")
  model RoomSetpointTemp is Wolf.RoomSetpointTemp;

  /** operating mode */
  @Ebus.example("value HeatingProgram1", "50 22 09 12 01", "0b 00")
  model OperatingMode is Wolf.OperatingMode;

  /** software version, major part */
  @Ebus.example("value 327", "50 22 45 99 01", "47 01")
  model VersionMajor is Wolf.UnitVersionMajor;

  // Settings; their write side is in Room_write_inc.

  /** normal room temperature setpoint */
  @wcrc(0x05, 0x00)
  @inherit(crcr)
  @Ebus.example("value 20.5", "50 22 70 05 00", "cd 00")
  model RoomNormalTemp {
    @minValue(16)
    @maxValue(35)
    @step(0.5)
    value: otemp10;
  }

  /** steepness of the heating curve */
  @wcrc(0x0e, 0x01)
  @inherit(crcr)
  @Ebus.example("value 18.5", "50 22 cd 0e 01", "b9 00")
  @Ebus.example("value 19.5", "50 22 cd 0e 01", "c3 00")
  @Ebus.example("value 20.5", "50 22 cd 0e 01", "cd 00")
  model GradientCurve {
    // 2.5 to 40.0: no range here, a bound of an integer type cannot be fractional
    @divisor(10)
    value: SIN;
  }
}

// The summer / winter changeover of the units whose settings are written (circuits 1 to 3): "off" is read, not written.
// Both fields are named "value" in the CSV.
namespace Room_changeover_inc {
  /** outside temperature of the summer / winter changeover; -40.0 = off */
  @wcrc(0x16, 0x01)
  @inherit(crcr)
  @Ebus.example("value 14.5", "50 22 25 16 01", "91 00")
  @Ebus.example("value -40.0", "50 22 25 16 01", "70 fe")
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
}

// The same register where nothing is written (circuits 4 to 8): no range.
namespace Room_changeover_read_inc {
  /** outside temperature of the summer / winter changeover; -40.0 = off */
  @wcrc(0x16, 0x01)
  @inherit(crcr)
  @Ebus.example("value 20.0", "50 22 25 16 01", "c8 00")
  model SummerWinterChangeOverTemp {
    value: otemp10;
  }
}

// The setback and frost protection setpoints of a unit with its own store, answered by a module too.
// 75 answers them from the store of the unit at 35: read only there, in 75.w.fs2.
namespace Room_level_inc {
  /** setback room temperature setpoint */
  @wcrc(0x08, 0x00)
  @inherit(crcr)
  @Ebus.example("value 13.5", "50 22 58 08 00", "87 00")
  model RoomSetbackTemp {
    // 10.0 to 21.5: no range here, a bound of an integer type cannot be fractional
    value: otemp10;
  }

  /** room temperature setpoint of the frost protection */
  @wcrc(0x14, 0x0a)
  @inherit(crcr)
  @Ebus.example("value 8.5", "50 22 96 14 0a", "55 00")
  @Ebus.example("value 7.5", "50 22 96 14 0a", "4b 00")
  model RoomFrostProtectionTemp {
    @minValue(4)
    @maxValue(16)
    @step(0.5)
    value: otemp10;
  }
}

// Hot-water settings whose coding was shown by the vendor tool on the simulator, for the circuits whose room
// unit answered these registers (35, 75, f5). Read side.
namespace Room_read_inc {
  // Both states shown and written by the vendor tool on the simulator, 0 answered by real devices
  // (evidence legionella-solar-circulation-2026-12-25), 1 after a write (write-tests-2-2026-12-27).
  /** solar recovery during the legionella protection */
  model LegionellaSolar is Wolf.LegionellaSolar;

  /** circulation pump during the legionella protection of a room unit */
  model CircWithLegionella is Wolf.UnitCircWithLegionella;

  /** hot-water switching differential (P602), below the setpoint */
  model DHWSwitchDiff is Wolf.UnitDHWSwitchDiff;

  // Quarter hours since midnight, as the system manager's register of the same number (evidence
  // legionella-start-time-room-units).
  /** start time of the legionella protection (P607), in quarter hours since midnight */
  @ext(0xd5, 0xf4, 0xfd)
  @inherit(crcr)
  @Ebus.example("value 22:00", "50 22 d5 f4 fd", "58 00")
  model LegionellaStartTime {
    value: TTQ;

    @maxLength(1)
    ign: IGN;
  }

  // Second path to two registers, 293 and 294, in one: high byte the minute. Read on a WCM-FS 96.22 beside SystemHour and SystemMinute, and on
  // the units 27.26 at 35, 75 and f5, each at the minute of the read. No unit of circuits 4 to 8 was read: not in their files.
  // 0x8000, no value, would read 0:128: the range of the minute refuses it. A range needs both bounds, the emitter drops a lone maximum.
  // Evidence: room-unit-time-register.
  /** clock of the room unit, hour and minute in one register; SystemHour and SystemMinute */
  @auth("service")
  @ext(0x04, 0x09, 0x00)
  @inherit(crcr)
  @Ebus.example("value 22:24", "50 22 04 09 00", "16 18")
  @Ebus.example("value 22:42", "50 22 04 09 00", "16 2a")
  model SystemTime {
    /** hour of the clock */
    @minValue(0)
    @maxValue(23)
    Hour: UCH;

    /** minute of the clock */
    @minValue(0)
    @maxValue(59)
    Minute: UCH;
  }

  // Second path to the flow temperature the boiler broadcasts (Status), kept by the unit: it can lag behind the last broadcast, and it is not
  // the reading of the boiler's own sensor. Read on a WCM-FS 96.22 at 35 beside the status of a WTC-A 03.15, whose Status the entry names; on
  // another boiler its own Status would be the twin, not seen. Units 27.26 behind a system manager answered 0x8000, no value, at 35 and f5.
  // Evidence: room-unit-boiler-flow-register.
  /** flow temperature of the boiler as the room unit holds it, on a unit without a system manager; Status SupplyTemp of the boiler */
  @auth("service")
  @ext(0x28, 0x0d, 0x00)
  @inherit(crcr)
  @Ebus.example("value 33.0", "50 22 28 0d 00", "4a 01")
  @Ebus.example("value 58.0", "50 22 28 0d 00", "44 02")
  model BoilerSupplyTemp {
    value: otemp10;
  }
}

// The same requests for circuits 4 to 8. No device at their addresses has answered these registers, which the
// rule for a coding from the vendor tool asks for: hypotheses (h541 to h544).
namespace Room_unread_inc {
  /** solar recovery during the legionella protection; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model LegionellaSolar is Wolf.LegionellaSolar;

  /** circulation pump during the legionella protection of a room unit; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model CircWithLegionella is Wolf.UnitCircWithLegionella;

  /** hot-water switching differential (P602), below the setpoint; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model DHWSwitchDiff is Wolf.UnitDHWSwitchDiff;

  /** start time of the legionella protection (P607), in quarter hours since midnight; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model LegionellaStartTime is Room_read_inc.LegionellaStartTime;
}

// Read side of a room unit, same on every circuit.
namespace Room_inc {
  // Hypotheses (hypotheses/records.toml of the workbench, h433, h435, h553): read-only messages
  // whose meaning comes from the vendor service tool's forms, not from a display comparison.
  // Level NOT_YET_CONFIRMED: hidden from a client without that level.

  /** use of a solar yield for the hot water; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model SolarYieldDHW is Wolf.HcSolarYieldDHW;

  /** when a solar yield is used for the hot water; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model SolarYieldDHWCondition is Wolf.HcSolarYieldDHWCondition;

  /** start temperature of the screed drying; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model ScreedStartTemp is Wolf.HcScreedStartTemp;

  /** days at the start temperature of the screed drying, functional heating; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model ScreedStartDays is Wolf.HcScreedStartDays;

  /** maximum temperature of the functional heating of the screed; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model ScreedFunctionalMaxTemp is Wolf.HcScreedFunctionalMaxTemp;

  /** days at the maximum temperature of the functional heating of the screed; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model ScreedFunctionalMaxDays is Wolf.HcScreedFunctionalMaxDays;

  /** cooling days of the functional heating of the screed; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model ScreedFunctionalCoolingDays is Wolf.HcScreedFunctionalCoolingDays;

  /** heating-up days of the curing heating of the screed; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model ScreedCuringHeatingDays is Wolf.HcScreedCuringHeatingDays;

  /** maximum temperature of the curing heating of the screed; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model ScreedCuringMaxTemp is Wolf.HcScreedCuringMaxTemp;

  /** days at the maximum temperature of the curing heating of the screed; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model ScreedCuringMaxDays is Wolf.HcScreedCuringMaxDays;

  /** cooling days of the curing heating of the screed; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model ScreedCuringCoolingDays is Wolf.HcScreedCuringCoolingDays;

  /** enabling of the hot-water setpoints, a number whose values are not known; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model DHWSetpointEnable is Wolf.HcDHWSetpointEnable;

  /** set when the circuit is a hot-water circuit (bit 0x40 of register 104); hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model DHWCircuit is Wolf.HcCircuitFlags;

  /** presence override of the room unit, present or absent; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model Presence is Wolf.HcPresence;

  // Values of the heating circuit, read side only.

  /** flow temperature the heating circuit requests from the heat source */
  @Ebus.example("value 42.3", "50 22 b8 02 00", "a7 01")
  @Ebus.example("value 45.0", "50 22 b8 02 00", "c2 01")
  @Ebus.example("value 45.8", "50 22 b8 02 00", "ca 01")
  model HeatDemandTemp is Wolf.HeatDemandTemp;

  // Second paths to two bytes of the heat demand (PowerDemand), which ebusd receives and cannot ask for. A unit that handles
  // the hot water itself, a WCM-FS 96.22 without a system manager, held the same values as its telegram through a scheduled
  // change and a hot-water push. A unit behind a system manager answered 0x8000, no value. Evidence: ww-push-room-unit.

  /** hot-water setpoint in force, on a room unit that handles the hot water itself; PowerDemand DHWSetTemp */
  @auth("service")
  @ext(0xe4, 0x03, 0x00)
  @Ebus.example("normal period or push, 50.0", "50 22 e4 03 00", "f4 01")
  @Ebus.example("reduced period, 40.0", "50 22 e4 03 00", "90 01")
  model DHWSetValue is CrcRead<otemp10>;

  /** circulation request, 3 off and 4 on, on a room unit that handles the hot water itself; PowerDemand Action */
  @auth("service")
  @ext(0x9a, 0x0f, 0x0a)
  @Ebus.example("no request", "50 22 9a 0f 0a", "03 00")
  @Ebus.example(
    "circulation run of a hot-water push",
    "50 22 9a 0f 0a",
    "04 00"
  )
  model CirculationRequest is CrcRead<SIN>;

  /** outside temperature */
  @Ebus.example("value 15.0", "50 22 74 0c 00", "96 00")
  model OutsideTemp is Wolf.OutsideTemp;

  /** outside temperature, weighted over time */
  @Ebus.example("value 13.4", "50 22 7e 0c 0a", "86 00")
  model OutsideWeightedTemp is Wolf.OutsideWeightedTemp;

  /** room temperature */
  @Ebus.example("value 28.2", "50 22 ec 11 00", "1a 01")
  @Ebus.example("value 28.4", "50 22 ec 11 00", "1c 01")
  model RoomTemp is Wolf.RoomTemp;

  /** outside temperature, mixed */
  @Ebus.example("value 11.2", "50 22 5a 1a 0a", "70 00")
  @Ebus.example("value 9.2", "50 22 5a 1a 0a", "5c 00")
  model OutsideMixedTemp is Wolf.OutsideMixedTemp;

  // The same text on the read and the write line; written on circuits 1 to 3 only (Room_loading_write_inc).
  /** heating circuit type; a change resets the slope and can change the maximum flow temperature (50 °C at most for a floor type): check both afterwards */
  @Ebus.example("value Radiator60", "50 22 19 73 09", "02 00")
  @Ebus.example("value Radiator70", "50 22 19 73 09", "03 00")
  model HeatingCircuitType is Wolf.HeatingCircuitType;

  /** software version, minor part */
  @Ebus.example("value 26", "50 22 a1 9a 01", "1a 00")
  model VersionMinor is Wolf.UnitVersionMinor;

  // Hot-water settings as the room unit stores them; the system manager prepares the hot water on
  // this installation, its values are the ones in use. Written through the parts at the end of this file.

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

  /** running time of the circulation pump during the legionella protection and at the start of a hot-water push */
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

  /** maximum flow temperature */
  @wcrc(0x28, 0x00)
  @inherit(crcr)
  @Ebus.example("value 74.5", "50 22 64 28 00", "e9 02")
  model SupplyMaxTemp {
    @minValue(8)
    @maxValue(82)
    @step(0.5)
    value: otemp10;
  }

  /** minimum flow temperature */
  @wcrc(0x2b, 0x01)
  @inherit(crcr)
  @Ebus.example("value 8.5", "50 22 81 2b 01", "55 00")
  model SupplyMinTemp {
    @minValue(8)
    @maxValue(82)
    @step(0.5)
    value: otemp10;
  }

  /** configured hot water setpoint */
  @wcrc(0x13, 0x00)
  @inherit(crcr)
  @Ebus.example("value 49.5", "50 22 54 13 00", "ef 01")
  model DHWSetpoint {
    @minValue(40)
    @maxValue(60)
    @step(0.5)
    value: otemp10;
  }

  /** temperature level during a holiday period */
  @wcrc(0x3d, 0x01)
  @inherit(crcr)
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
  @inherit(crcr)
  @Ebus.example("value ConstantFlow", "50 22 25 41 01", "00 00")
  model ControlVariation {
    value: controlVariation;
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
  @inherit(crcr)
  @Ebus.example("value 45", "50 22 b1 10 01", "03 00")
  @Ebus.example("value 30", "50 22 b1 10 01", "02 00")
  model SwitchOnRuntime {
    @minValue(0)
    @maxValue(240)
    @step(15)
    @factor(15)
    value: minutes16;
  }

  /** start optimisation the room unit currently applies, in minutes */
  model CurrentStartOptimisation is Wolf.CurrentStartOptimisation;

  /** fault code of the room unit, 0 when no fault is pending */
  @Ebus.example("value 0", "50 22 5c 01 00", "00 00")
  model ErrorStatus is Wolf.RoomUnitErrorStatus;

  /** function of input H1 of the room unit; with the contact closed a change acts within seconds, and 0 holds the circuit at frost protection */
  model InputH1Function is Wolf.RoomUnitInputH1Function;

  /** delay WTC, in seconds */
  model WTCDelay is Wolf.WTCDelay;

  /** screed drying function */
  model ScreedDryingFunction is Wolf.ScreedDryingFunction;

  /** boiler boost offset: added to the flow setpoint for the demand to the heat source */
  @wcrc(0x11, 0x01)
  @inherit(crcr)
  @Ebus.example("value 2.0", "50 22 ed 11 01", "14 00")
  @Ebus.example("value 1.5", "50 22 ed 11 01", "0f 00")
  model BoilerMCBoostTemp {
    @minValue(0)
    @maxValue(20)
    @step(0.5)
    value: diff10;
  }
}

// Read side of a room unit of circuits 1 to 3 that a part taken under a condition cannot hold: the
// grouped reads, whose @fills ebusd resolves at load to unconditional messages only, with the holiday
// dates they fill (a part of their own under a condition: Room_date_inc), and the frost
// protection limit, whose "off" is told from a setting by the range of its write line.
namespace Room_plain_inc {
  // Holiday period: start and end date, three registers each, read and written from 0xff: day,
  // month and year, the calendar values (the operator's log reports the year set back to 0
  // when the start written is the day of the write).
  // Without a period the vendor service tool writes 0 to all six registers: the read line takes 0,
  // which ebusd refused as out of range; the write line keeps 1 to 31 and 1 to 12. Both fields
  // are named "value" in the CSV.
  // A unit takes 0 for the day and the year, not for the month: it acknowledges and keeps the old
  // month (evidence write-tests-2-2026-12-27). To clear a period, write 0 to the two years: that is
  // also what is left after the operating mode was set to Standby and back.

  /** day of the month on which the holiday period starts */
  @wcrc(0x1b, 0x01)
  @inherit(crcr)
  @Ebus.example("value 29", "50 22 0d 1b 01", "1d 00")
  model HolidayStartDay {
    @in(false)
    @minValue(0)
    @maxValue(31)
    value: SIN;

    @out(true)
    @minValue(1)
    @maxValue(31)
    Value: SIN;
  }

  /** month in which the holiday period starts */
  @wcrc(0x1c, 0x01)
  @inherit(crcr)
  @Ebus.example("value 9", "50 22 c5 1c 01", "09 00")
  model HolidayStartMonth {
    @in(false)
    @minValue(0)
    @maxValue(12)
    value: SIN;

    @out(true)
    @minValue(1)
    @maxValue(12)
    Value: SIN;
  }

  // The year on two digits (26 for 2026), as the unit's display and the vendor service tool show it;
  // 0 = no period. Read 26 and 27 for a period from 24 December to 1 January.

  /** year of the start date of the holiday period, two digits; 0 = no period */
  @wcrc(0x1d, 0x01)
  @inherit(crcr)
  @Ebus.example("value 24", "50 22 99 1d 01", "18 00")
  model HolidayStartYear {
    @minValue(0)
    @maxValue(99)
    value: SIN;
  }

  /** day of the month on which the holiday period ends */
  @wcrc(0x1e, 0x01)
  @inherit(crcr)
  @Ebus.example("value 2", "50 22 7d 1e 01", "02 00")
  model HolidayEndDay {
    @in(false)
    @minValue(0)
    @maxValue(31)
    value: SIN;

    @out(true)
    @minValue(1)
    @maxValue(31)
    Value: SIN;
  }

  /** month in which the holiday period ends */
  @wcrc(0x1f, 0x01)
  @inherit(crcr)
  @Ebus.example("value 10", "50 22 21 1f 01", "0a 00")
  model HolidayEndMonth {
    @in(false)
    @minValue(0)
    @maxValue(12)
    value: SIN;

    @out(true)
    @minValue(1)
    @maxValue(12)
    Value: SIN;
  }

  // The year on two digits, as for the start date; 0 = no period.

  /** year of the end date of the holiday period, two digits; 0 = no period */
  @wcrc(0x20, 0x01)
  @inherit(crcr)
  @Ebus.example("value 24", "50 22 3d 20 01", "18 00")
  model HolidayEndYear {
    @minValue(0)
    @maxValue(99)
    value: SIN;
  }

  // The vendor service tool lists "off" below 0 and stores it as +1.0 (raw 0a 00): its write of
  // "off" sent be 02 0a 00 and nothing else (simulator write test, 2026-12-19, W2). A reading of
  // +1.0 is therefore "off", and the read line takes -20 to 1 so that ebusd decodes it (with -20 to
  // 0 it refused the answer as out of range). The write line keeps -20 to 0: "off" is not written
  // through these definitions. Both fields are named "value" in the CSV.

  /** outside temperature below which the frost protection starts; 1.0 = off */
  @wcrc(0xbe, 0x02)
  @inherit(crcr)
  @Ebus.example("value 0.0", "50 22 b2 be 02", "00 00")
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

  // Composite read (carrier): the three start-date registers read in one 50 22 telegram
  // (id d9 1b01 1c01 1d01, grouped read recorded in evidence/grouped-reads.md). Each field
  // fills its own single-register message, so day/month/year keep their names and MQTT topics.
  // The carrier itself is not published. A stock ebusd ignores `fills` and reads the three
  // registers one by one (unchanged behaviour).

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
    day: SIN;

    @fills(HolidayStartMonth)
    month: SIN;

    @fills(HolidayStartYear)
    year: SIN;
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
    day: SIN;

    @fills(HolidayEndMonth)
    month: SIN;

    @fills(HolidayEndYear)
    year: SIN;
  }
}

// The same day and month where nothing is written (circuits 4 to 8, and the remote control's reads): no range; 0 = no date.
// No unit of these reads has answered on record: no example.
namespace Room_holiday_read_inc {
  /** day of the month on which the holiday period starts */
  @wcrc(0x1b, 0x01)
  @inherit(crcr)
  model HolidayStartDay {
    value: SIN;
  }

  /** month in which the holiday period starts */
  @wcrc(0x1c, 0x01)
  @inherit(crcr)
  model HolidayStartMonth {
    value: SIN;
  }

  /** day of the month on which the holiday period ends */
  @wcrc(0x1e, 0x01)
  @inherit(crcr)
  model HolidayEndDay {
    value: SIN;
  }

  /** month in which the holiday period ends */
  @wcrc(0x1f, 0x01)
  @inherit(crcr)
  model HolidayEndMonth {
    value: SIN;
  }
}

// The holiday dates without their grouped reads, for a part taken under a condition.
namespace Room_date_inc {
  /** day of the month on which the holiday period starts */
  model HolidayStartDay is Room_holiday_read_inc.HolidayStartDay;

  /** month in which the holiday period starts */
  model HolidayStartMonth is Room_holiday_read_inc.HolidayStartMonth;

  /** year of the start date of the holiday period, two digits; 0 = no period */
  model HolidayStartYear is Room_plain_inc.HolidayStartYear;

  /** day of the month on which the holiday period ends */
  model HolidayEndDay is Room_holiday_read_inc.HolidayEndDay;

  /** month in which the holiday period ends */
  model HolidayEndMonth is Room_holiday_read_inc.HolidayEndMonth;

  /** year of the end date of the holiday period, two digits; 0 = no period */
  model HolidayEndYear is Room_plain_inc.HolidayEndYear;
}

// Read side of a unit with its own store: the programs and three settings.
namespace Room_own_inc {
  /** reduced periods: frost protection or setback (parameter 501) */
  @Ebus.example("value Setback", "50 22 35 32 01", "01 00")
  model ReducedOperation is Wolf.ReducedOperation;

  /** building construction, heavy or light (parameter 504) */
  @Ebus.example("value Light", "50 22 65 28 01", "01 00")
  model BuildingConstruction is Wolf.BuildingConstruction;

  // Weekly heating programs: three switch-time slots per weekday, read and written (the room
  // unit takes a slot from the address of ebusd).

  // Heating program 1

  /** heating program 1, Monday slot 1 */
  @wcrc(0x10, 0x14)
  @Ebus.example(
    "totime 18:00, toenabled Enabled, fromtime 06:30, fromenabled Enabled",
    "50 22 a4 10 14",
    "48 1a"
  )
  model HCProgram1Mon1 is Wolf.SwitchTimes;

  /** heating program 1, Monday slot 2 */
  @wcrc(0x11, 0x14)
  model HCProgram1Mon2 is Wolf.SwitchTimes;

  /** heating program 1, Monday slot 3 */
  @wcrc(0x12, 0x14)
  model HCProgram1Mon3 is Wolf.SwitchTimes;

  /** heating program 1, Tuesday slot 1 */
  @wcrc(0x20, 0x14)
  @Ebus.example(
    "totime 22:30, toenabled Enabled, fromtime 06:30, fromenabled Enabled",
    "50 22 28 20 14",
    "5a 1a"
  )
  @Ebus.example(
    "totime 18:00, toenabled Enabled, fromtime 06:30, fromenabled Enabled",
    "50 22 28 20 14",
    "48 1a"
  )
  model HCProgram1Tue1 is Wolf.SwitchTimes;

  /** heating program 1, Tuesday slot 2 */
  @wcrc(0x21, 0x14)
  model HCProgram1Tue2 is Wolf.SwitchTimes;

  /** heating program 1, Tuesday slot 3 */
  @wcrc(0x22, 0x14)
  model HCProgram1Tue3 is Wolf.SwitchTimes;

  /** heating program 1, Wednesday slot 1 */
  @wcrc(0x30, 0x14)
  @Ebus.example(
    "toenabled Disabled, fromenabled Disabled",
    "50 22 98 30 14",
    "80 80"
  )
  model HCProgram1Wed1 is Wolf.SwitchTimes;

  /** heating program 1, Wednesday slot 2 */
  @wcrc(0x31, 0x14)
  model HCProgram1Wed2 is Wolf.SwitchTimes;

  /** heating program 1, Wednesday slot 3 */
  @wcrc(0x32, 0x14)
  model HCProgram1Wed3 is Wolf.SwitchTimes;

  /** heating program 1, Thursday slot 1 */
  @wcrc(0x40, 0x14)
  @Ebus.example(
    "totime 18:00, toenabled Enabled, fromtime 06:30, fromenabled Enabled",
    "50 22 6c 40 14",
    "48 1a"
  )
  model HCProgram1Thu1 is Wolf.SwitchTimes;

  /** heating program 1, Thursday slot 2 */
  @wcrc(0x41, 0x14)
  model HCProgram1Thu2 is Wolf.SwitchTimes;

  /** heating program 1, Thursday slot 3 */
  @wcrc(0x42, 0x14)
  model HCProgram1Thu3 is Wolf.SwitchTimes;

  /** heating program 1, Friday slot 1 */
  @wcrc(0x50, 0x14)
  @Ebus.example(
    "totime 18:00, toenabled Enabled, fromtime 06:30, fromenabled Enabled",
    "50 22 dc 50 14",
    "48 1a"
  )
  model HCProgram1Fri1 is Wolf.SwitchTimes;

  /** heating program 1, Friday slot 2 */
  @wcrc(0x51, 0x14)
  model HCProgram1Fri2 is Wolf.SwitchTimes;

  /** heating program 1, Friday slot 3 */
  @wcrc(0x52, 0x14)
  model HCProgram1Fri3 is Wolf.SwitchTimes;

  /** heating program 1, Saturday slot 1 */
  @wcrc(0x60, 0x14)
  @Ebus.example(
    "toenabled Disabled, fromenabled Disabled",
    "50 22 50 60 14",
    "80 80"
  )
  model HCProgram1Sat1 is Wolf.SwitchTimes;

  /** heating program 1, Saturday slot 2 */
  @wcrc(0x61, 0x14)
  model HCProgram1Sat2 is Wolf.SwitchTimes;

  /** heating program 1, Saturday slot 3 */
  @wcrc(0x62, 0x14)
  model HCProgram1Sat3 is Wolf.SwitchTimes;

  /** heating program 1, Sunday slot 1 */
  @wcrc(0x70, 0x14)
  @Ebus.example(
    "toenabled Disabled, fromenabled Disabled",
    "50 22 e0 70 14",
    "80 80"
  )
  model HCProgram1Sun1 is Wolf.SwitchTimes;

  /** heating program 1, Sunday slot 2 */
  @wcrc(0x71, 0x14)
  model HCProgram1Sun2 is Wolf.SwitchTimes;

  /** heating program 1, Sunday slot 3 */
  @wcrc(0x72, 0x14)
  model HCProgram1Sun3 is Wolf.SwitchTimes;

  // Heating program 2

  /** heating program 2, Monday slot 1 */
  @wcrc(0x10, 0x15)
  model HCProgram2Mon1 is Wolf.SwitchTimes;

  /** heating program 2, Monday slot 2 */
  @wcrc(0x11, 0x15)
  model HCProgram2Mon2 is Wolf.SwitchTimes;

  /** heating program 2, Monday slot 3 */
  @wcrc(0x12, 0x15)
  model HCProgram2Mon3 is Wolf.SwitchTimes;

  /** heating program 2, Tuesday slot 1 */
  @wcrc(0x20, 0x15)
  model HCProgram2Tue1 is Wolf.SwitchTimes;

  /** heating program 2, Tuesday slot 2 */
  @wcrc(0x21, 0x15)
  model HCProgram2Tue2 is Wolf.SwitchTimes;

  /** heating program 2, Tuesday slot 3 */
  @wcrc(0x22, 0x15)
  model HCProgram2Tue3 is Wolf.SwitchTimes;

  /** heating program 2, Wednesday slot 1 */
  @wcrc(0x30, 0x15)
  model HCProgram2Wed1 is Wolf.SwitchTimes;

  /** heating program 2, Wednesday slot 2 */
  @wcrc(0x31, 0x15)
  model HCProgram2Wed2 is Wolf.SwitchTimes;

  /** heating program 2, Wednesday slot 3 */
  @wcrc(0x32, 0x15)
  model HCProgram2Wed3 is Wolf.SwitchTimes;

  /** heating program 2, Thursday slot 1 */
  @wcrc(0x40, 0x15)
  model HCProgram2Thu1 is Wolf.SwitchTimes;

  /** heating program 2, Thursday slot 2 */
  @wcrc(0x41, 0x15)
  model HCProgram2Thu2 is Wolf.SwitchTimes;

  /** heating program 2, Thursday slot 3 */
  @wcrc(0x42, 0x15)
  model HCProgram2Thu3 is Wolf.SwitchTimes;

  /** heating program 2, Friday slot 1 */
  @wcrc(0x50, 0x15)
  model HCProgram2Fri1 is Wolf.SwitchTimes;

  /** heating program 2, Friday slot 2 */
  @wcrc(0x51, 0x15)
  model HCProgram2Fri2 is Wolf.SwitchTimes;

  /** heating program 2, Friday slot 3 */
  @wcrc(0x52, 0x15)
  model HCProgram2Fri3 is Wolf.SwitchTimes;

  /** heating program 2, Saturday slot 1 */
  @wcrc(0x60, 0x15)
  model HCProgram2Sat1 is Wolf.SwitchTimes;

  /** heating program 2, Saturday slot 2 */
  @wcrc(0x61, 0x15)
  model HCProgram2Sat2 is Wolf.SwitchTimes;

  /** heating program 2, Saturday slot 3 */
  @wcrc(0x62, 0x15)
  model HCProgram2Sat3 is Wolf.SwitchTimes;

  /** heating program 2, Sunday slot 1 */
  @wcrc(0x70, 0x15)
  model HCProgram2Sun1 is Wolf.SwitchTimes;

  /** heating program 2, Sunday slot 2 */
  @wcrc(0x71, 0x15)
  model HCProgram2Sun2 is Wolf.SwitchTimes;

  /** heating program 2, Sunday slot 3 */
  @wcrc(0x72, 0x15)
  model HCProgram2Sun3 is Wolf.SwitchTimes;

  // Heating program 3

  /** heating program 3, Monday slot 1 */
  @wcrc(0x10, 0x16)
  model HCProgram3Mon1 is Wolf.SwitchTimes;

  /** heating program 3, Monday slot 2 */
  @wcrc(0x11, 0x16)
  model HCProgram3Mon2 is Wolf.SwitchTimes;

  /** heating program 3, Monday slot 3 */
  @wcrc(0x12, 0x16)
  model HCProgram3Mon3 is Wolf.SwitchTimes;

  /** heating program 3, Tuesday slot 1 */
  @wcrc(0x20, 0x16)
  model HCProgram3Tue1 is Wolf.SwitchTimes;

  /** heating program 3, Tuesday slot 2 */
  @wcrc(0x21, 0x16)
  model HCProgram3Tue2 is Wolf.SwitchTimes;

  /** heating program 3, Tuesday slot 3 */
  @wcrc(0x22, 0x16)
  model HCProgram3Tue3 is Wolf.SwitchTimes;

  /** heating program 3, Wednesday slot 1 */
  @wcrc(0x30, 0x16)
  model HCProgram3Wed1 is Wolf.SwitchTimes;

  /** heating program 3, Wednesday slot 2 */
  @wcrc(0x31, 0x16)
  model HCProgram3Wed2 is Wolf.SwitchTimes;

  /** heating program 3, Wednesday slot 3 */
  @wcrc(0x32, 0x16)
  model HCProgram3Wed3 is Wolf.SwitchTimes;

  /** heating program 3, Thursday slot 1 */
  @wcrc(0x40, 0x16)
  model HCProgram3Thu1 is Wolf.SwitchTimes;

  /** heating program 3, Thursday slot 2 */
  @wcrc(0x41, 0x16)
  model HCProgram3Thu2 is Wolf.SwitchTimes;

  /** heating program 3, Thursday slot 3 */
  @wcrc(0x42, 0x16)
  model HCProgram3Thu3 is Wolf.SwitchTimes;

  /** heating program 3, Friday slot 1 */
  @wcrc(0x50, 0x16)
  model HCProgram3Fri1 is Wolf.SwitchTimes;

  /** heating program 3, Friday slot 2 */
  @wcrc(0x51, 0x16)
  model HCProgram3Fri2 is Wolf.SwitchTimes;

  /** heating program 3, Friday slot 3 */
  @wcrc(0x52, 0x16)
  model HCProgram3Fri3 is Wolf.SwitchTimes;

  /** heating program 3, Saturday slot 1 */
  @wcrc(0x60, 0x16)
  model HCProgram3Sat1 is Wolf.SwitchTimes;

  /** heating program 3, Saturday slot 2 */
  @wcrc(0x61, 0x16)
  model HCProgram3Sat2 is Wolf.SwitchTimes;

  /** heating program 3, Saturday slot 3 */
  @wcrc(0x62, 0x16)
  model HCProgram3Sat3 is Wolf.SwitchTimes;

  /** heating program 3, Sunday slot 1 */
  @wcrc(0x70, 0x16)
  model HCProgram3Sun1 is Wolf.SwitchTimes;

  /** heating program 3, Sunday slot 2 */
  @wcrc(0x71, 0x16)
  model HCProgram3Sun2 is Wolf.SwitchTimes;

  /** heating program 3, Sunday slot 3 */
  @wcrc(0x72, 0x16)
  model HCProgram3Sun3 is Wolf.SwitchTimes;

  // Weekly hot-water and circulation programs as stored by the room unit, read and written.

  // Hot-water program, as stored in the room unit. Where a system manager prepares the hot
  // water, the program of the manager is the one applied (see 50.w.em1), not this one.

  /** hot-water program stored in the room unit, Monday slot 1 */
  @wcrc(0x10, 0x17)
  @Ebus.example(
    "totime 21:00, toenabled Enabled, fromtime 05:00, fromenabled Enabled",
    "50 22 a7 10 17",
    "54 14"
  )
  model DHWProgramMon1 is Wolf.SwitchTimes;

  /** hot-water program stored in the room unit, Monday slot 2 */
  @wcrc(0x11, 0x17)
  model DHWProgramMon2 is Wolf.SwitchTimes;

  /** hot-water program stored in the room unit, Monday slot 3 */
  @wcrc(0x12, 0x17)
  model DHWProgramMon3 is Wolf.SwitchTimes;

  /** hot-water program stored in the room unit, Tuesday slot 1 */
  @wcrc(0x20, 0x17)
  @Ebus.example(
    "totime 21:00, toenabled Enabled, fromtime 05:00, fromenabled Enabled",
    "50 22 2b 20 17",
    "54 14"
  )
  model DHWProgramTue1 is Wolf.SwitchTimes;

  /** hot-water program stored in the room unit, Tuesday slot 2 */
  @wcrc(0x21, 0x17)
  model DHWProgramTue2 is Wolf.SwitchTimes;

  /** hot-water program stored in the room unit, Tuesday slot 3 */
  @wcrc(0x22, 0x17)
  model DHWProgramTue3 is Wolf.SwitchTimes;

  /** hot-water program stored in the room unit, Wednesday slot 1 */
  @wcrc(0x30, 0x17)
  @Ebus.example(
    "totime 21:00, toenabled Enabled, fromtime 05:00, fromenabled Enabled",
    "50 22 9b 30 17",
    "54 14"
  )
  model DHWProgramWed1 is Wolf.SwitchTimes;

  /** hot-water program stored in the room unit, Wednesday slot 2 */
  @wcrc(0x31, 0x17)
  model DHWProgramWed2 is Wolf.SwitchTimes;

  /** hot-water program stored in the room unit, Wednesday slot 3 */
  @wcrc(0x32, 0x17)
  model DHWProgramWed3 is Wolf.SwitchTimes;

  /** hot-water program stored in the room unit, Thursday slot 1 */
  @wcrc(0x40, 0x17)
  @Ebus.example(
    "totime 21:00, toenabled Enabled, fromtime 05:00, fromenabled Enabled",
    "50 22 6f 40 17",
    "54 14"
  )
  model DHWProgramThu1 is Wolf.SwitchTimes;

  /** hot-water program stored in the room unit, Thursday slot 2 */
  @wcrc(0x41, 0x17)
  model DHWProgramThu2 is Wolf.SwitchTimes;

  /** hot-water program stored in the room unit, Thursday slot 3 */
  @wcrc(0x42, 0x17)
  model DHWProgramThu3 is Wolf.SwitchTimes;

  /** hot-water program stored in the room unit, Friday slot 1 */
  @wcrc(0x50, 0x17)
  @Ebus.example(
    "totime 21:00, toenabled Enabled, fromtime 05:00, fromenabled Enabled",
    "50 22 df 50 17",
    "54 14"
  )
  model DHWProgramFri1 is Wolf.SwitchTimes;

  /** hot-water program stored in the room unit, Friday slot 2 */
  @wcrc(0x51, 0x17)
  model DHWProgramFri2 is Wolf.SwitchTimes;

  /** hot-water program stored in the room unit, Friday slot 3 */
  @wcrc(0x52, 0x17)
  model DHWProgramFri3 is Wolf.SwitchTimes;

  /** hot-water program stored in the room unit, Saturday slot 1 */
  @wcrc(0x60, 0x17)
  @Ebus.example(
    "totime 22:00, toenabled Enabled, fromtime 06:00, fromenabled Enabled",
    "50 22 53 60 17",
    "58 18"
  )
  model DHWProgramSat1 is Wolf.SwitchTimes;

  /** hot-water program stored in the room unit, Saturday slot 2 */
  @wcrc(0x61, 0x17)
  model DHWProgramSat2 is Wolf.SwitchTimes;

  /** hot-water program stored in the room unit, Saturday slot 3 */
  @wcrc(0x62, 0x17)
  model DHWProgramSat3 is Wolf.SwitchTimes;

  /** hot-water program stored in the room unit, Sunday slot 1 */
  @wcrc(0x70, 0x17)
  @Ebus.example(
    "totime 22:00, toenabled Enabled, fromtime 06:00, fromenabled Enabled",
    "50 22 e3 70 17",
    "58 18"
  )
  model DHWProgramSun1 is Wolf.SwitchTimes;

  /** hot-water program stored in the room unit, Sunday slot 2 */
  @wcrc(0x71, 0x17)
  model DHWProgramSun2 is Wolf.SwitchTimes;

  /** hot-water program stored in the room unit, Sunday slot 3 */
  @wcrc(0x72, 0x17)
  model DHWProgramSun3 is Wolf.SwitchTimes;

  // Circulation program, as stored in the room unit; see the note on the hot-water program.

  /** circulation program stored in the room unit, Monday slot 1 */
  @wcrc(0x10, 0x1a)
  @Ebus.example(
    "totime 07:00, toenabled Enabled, fromtime 06:00, fromenabled Enabled",
    "50 22 aa 10 1a",
    "1c 18"
  )
  model CircProgramMon1 is Wolf.SwitchTimes;

  /** circulation program stored in the room unit, Monday slot 2 */
  @wcrc(0x11, 0x1a)
  model CircProgramMon2 is Wolf.SwitchTimes;

  /** circulation program stored in the room unit, Monday slot 3 */
  @wcrc(0x12, 0x1a)
  model CircProgramMon3 is Wolf.SwitchTimes;

  /** circulation program stored in the room unit, Tuesday slot 1 */
  @wcrc(0x20, 0x1a)
  @Ebus.example(
    "totime 07:00, toenabled Enabled, fromtime 06:00, fromenabled Enabled",
    "50 22 26 20 1a",
    "1c 18"
  )
  model CircProgramTue1 is Wolf.SwitchTimes;

  /** circulation program stored in the room unit, Tuesday slot 2 */
  @wcrc(0x21, 0x1a)
  model CircProgramTue2 is Wolf.SwitchTimes;

  /** circulation program stored in the room unit, Tuesday slot 3 */
  @wcrc(0x22, 0x1a)
  model CircProgramTue3 is Wolf.SwitchTimes;

  /** circulation program stored in the room unit, Wednesday slot 1 */
  @wcrc(0x30, 0x1a)
  @Ebus.example(
    "totime 07:00, toenabled Enabled, fromtime 06:00, fromenabled Enabled",
    "50 22 96 30 1a",
    "1c 18"
  )
  model CircProgramWed1 is Wolf.SwitchTimes;

  /** circulation program stored in the room unit, Wednesday slot 2 */
  @wcrc(0x31, 0x1a)
  model CircProgramWed2 is Wolf.SwitchTimes;

  /** circulation program stored in the room unit, Wednesday slot 3 */
  @wcrc(0x32, 0x1a)
  model CircProgramWed3 is Wolf.SwitchTimes;

  /** circulation program stored in the room unit, Thursday slot 1 */
  @wcrc(0x40, 0x1a)
  @Ebus.example(
    "totime 07:00, toenabled Enabled, fromtime 06:00, fromenabled Enabled",
    "50 22 62 40 1a",
    "1c 18"
  )
  model CircProgramThu1 is Wolf.SwitchTimes;

  /** circulation program stored in the room unit, Thursday slot 2 */
  @wcrc(0x41, 0x1a)
  model CircProgramThu2 is Wolf.SwitchTimes;

  /** circulation program stored in the room unit, Thursday slot 3 */
  @wcrc(0x42, 0x1a)
  model CircProgramThu3 is Wolf.SwitchTimes;

  /** circulation program stored in the room unit, Friday slot 1 */
  @wcrc(0x50, 0x1a)
  @Ebus.example(
    "totime 07:00, toenabled Enabled, fromtime 06:00, fromenabled Enabled",
    "50 22 d2 50 1a",
    "1c 18"
  )
  model CircProgramFri1 is Wolf.SwitchTimes;

  /** circulation program stored in the room unit, Friday slot 2 */
  @wcrc(0x51, 0x1a)
  model CircProgramFri2 is Wolf.SwitchTimes;

  /** circulation program stored in the room unit, Friday slot 3 */
  @wcrc(0x52, 0x1a)
  model CircProgramFri3 is Wolf.SwitchTimes;

  /** circulation program stored in the room unit, Saturday slot 1 */
  @wcrc(0x60, 0x1a)
  @Ebus.example(
    "totime 08:00, toenabled Enabled, fromtime 07:00, fromenabled Enabled",
    "50 22 5e 60 1a",
    "20 1c"
  )
  model CircProgramSat1 is Wolf.SwitchTimes;

  /** circulation program stored in the room unit, Saturday slot 2 */
  @wcrc(0x61, 0x1a)
  model CircProgramSat2 is Wolf.SwitchTimes;

  /** circulation program stored in the room unit, Saturday slot 3 */
  @wcrc(0x62, 0x1a)
  model CircProgramSat3 is Wolf.SwitchTimes;

  /** circulation program stored in the room unit, Sunday slot 1 */
  @wcrc(0x70, 0x1a)
  @Ebus.example(
    "totime 08:00, toenabled Enabled, fromtime 07:00, fromenabled Enabled",
    "50 22 ee 70 1a",
    "20 1c"
  )
  model CircProgramSun1 is Wolf.SwitchTimes;

  /** circulation program stored in the room unit, Sunday slot 2 */
  @wcrc(0x71, 0x1a)
  model CircProgramSun2 is Wolf.SwitchTimes;

  /** circulation program stored in the room unit, Sunday slot 3 */
  @wcrc(0x72, 0x1a)
  model CircProgramSun3 is Wolf.SwitchTimes;

  // Read only, from the vendor service tool's screens (evidence ebusd-test-session-2026-12-18).

  /** room temperature sensor the room unit uses */
  model RoomSensorConfig is Wolf.RoomSensorConfig;
}

// Read side of a remote control WCM-FB, seen at 35 and 75: read with 09 02.
namespace Room_fb_inc {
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
  @auth("NOT_YET_CONFIRMED")
  @ext(0x02, 0x00, 0x02)
  @inherit(svcr)
  model FbHeatDemandTemp {
    ...Room_inc.HeatDemandTemp;
  }

  /** outside temperature, mixed; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x1a, 0x0a, 0x02)
  @inherit(svcr)
  model FbOutsideMixedTemp {
    ...Room_inc.OutsideMixedTemp;
  }

  /** day of the legionella protection; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x01, 0x01, 0x02)
  @inherit(svcr)
  model FbDHWLegionellaDay {
    ...Room_inc.DHWLegionellaDay;
  }

  /** normal room temperature setpoint; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x05, 0x00, 0x02)
  @inherit(svcr)
  model FbRoomNormalTemp {
    ...Room_circuit_inc.RoomNormalTemp;
  }

  /** setback room temperature setpoint; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x08, 0x00, 0x02)
  @inherit(svcr)
  model FbRoomSetbackTemp {
    ...Room_level_inc.RoomSetbackTemp;
  }

  /** room temperature setpoint of the frost protection; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x14, 0x0a, 0x02)
  @inherit(svcr)
  model FbRoomFrostProtectionTemp {
    ...Room_level_inc.RoomFrostProtectionTemp;
  }

  /** steepness of the heating curve; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x0e, 0x01, 0x02)
  @inherit(svcr)
  model FbGradientCurve {
    ...Room_circuit_inc.GradientCurve;
  }

  /** outside temperature of the summer / winter changeover; -40.0 = off; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x16, 0x01, 0x02)
  @inherit(svcr)
  model FbSummerWinterChangeOverTemp {
    ...Room_changeover_read_inc.SummerWinterChangeOverTemp;
  }

  /** maximum flow temperature; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x28, 0x00, 0x02)
  @inherit(svcr)
  model FbSupplyMaxTemp {
    ...Room_inc.SupplyMaxTemp;
  }

  /** minimum flow temperature; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x2b, 0x01, 0x02)
  @inherit(svcr)
  model FbSupplyMinTemp {
    ...Room_inc.SupplyMinTemp;
  }

  /** configured hot water setpoint; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x13, 0x00, 0x02)
  @inherit(svcr)
  model FbDHWSetpoint {
    ...Room_inc.DHWSetpoint;
  }

  /** day of the month on which the holiday period starts; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x1b, 0x01, 0x02)
  @inherit(svcr)
  model FbHolidayStartDay {
    ...Room_holiday_read_inc.HolidayStartDay;
  }

  /** month in which the holiday period starts; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x1c, 0x01, 0x02)
  @inherit(svcr)
  model FbHolidayStartMonth {
    ...Room_holiday_read_inc.HolidayStartMonth;
  }

  /** day of the month on which the holiday period ends; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x1e, 0x01, 0x02)
  @inherit(svcr)
  model FbHolidayEndDay {
    ...Room_holiday_read_inc.HolidayEndDay;
  }

  /** month in which the holiday period ends; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x1f, 0x01, 0x02)
  @inherit(svcr)
  model FbHolidayEndMonth {
    ...Room_holiday_read_inc.HolidayEndMonth;
  }

  // The vendor tool takes 272 of a remote control in minutes, that of an FS 2.0 room unit in quarter hours.
  /** switch-on advance of a remote control, in minutes, 0 = off; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x10, 0x01, 0x02)
  @inherit(svcr)
  model FbSwitchOnAdvance {
    value: minutes16;
  }

  /** correction of the room sensor of a remote control; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x09, 0x01, 0x02)
  @inherit(svcr)
  model FbRoomSensorCorrection {
    value: diff10;
  }

  /** hot-water setpoint in effect (remote control); hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x03, 0x00, 0x02)
  @inherit(svcr)
  model FbDHWSetTemp {
    value: otemp10;
  }

  /** flow setpoint of the heating circuit (remote control); hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x04, 0x00, 0x02)
  @inherit(svcr)
  model FbSupplyHCSetTemp {
    value: otemp10;
  }

  /** flow temperature of the boiler (remote control); hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x0d, 0x00, 0x02)
  @inherit(svcr)
  model FbBoilerSupplyTemp {
    value: otemp10;
  }

  /** hot-water temperature (remote control); hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x0e, 0x00, 0x02)
  @inherit(svcr)
  model FbDHWTemp {
    value: otemp10;
  }

  /** room temperature (remote control); hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x11, 0x00, 0x02)
  @inherit(svcr)
  model FbRoomTemp {
    value: otemp10;
  }

  /** room setpoint in effect (remote control); hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x12, 0x00, 0x02)
  @inherit(svcr)
  model FbRoomSetpointTemp {
    value: otemp10;
  }

  // The list of the form has ten raw units an entry of 10 s: seconds.
  /** maximum mixer run time, in seconds (remote control); hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x2b, 0x00, 0x02)
  @inherit(svcr)
  model FbMixerRunTime {
    value: seconds16;
  }

  /** proportional room influence, -1 = off (remote control); hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x0f, 0x01, 0x02)
  @inherit(svcr)
  model FbRoomInfluenceP {
    value: SIN;
  }

  /** boiler boost above the mixer circuit (remote control); hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x11, 0x01, 0x02)
  @inherit(svcr)
  model FbBoilerMCBoostTemp {
    value: diff10;
  }

  /** adaptation of the heating curve, off or on (remote control); hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x15, 0x01, 0x02)
  @inherit(svcr)
  model FbAdaptation {
    value: onoff16;
  }

  /** screed drying function (remote control); hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x1a, 0x01, 0x02)
  @inherit(svcr)
  model FbScreedDryingFunction {
    value: screedDrying;
  }

  /** building construction of the heated rooms, heavy or light (remote control); hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x28, 0x01, 0x02)
  @inherit(svcr)
  model FbBuildingConstruction {
    value: buildingConstruction;
  }

  /** temperature level during a holiday period (remote control); hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x2d, 0x01, 0x02)
  @inherit(svcr)
  model FbHolidayTempLevel {
    value: holidayLevel;
  }

  // A quarter hour of the form is 15 raw units: minutes, as FbSwitchOnAdvance.
  /** switch-off advance, in minutes, 0 = off (remote control); hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x2e, 0x01, 0x02)
  @inherit(svcr)
  model FbSwitchOffAdvance {
    value: minutes16;
  }

  /** maximum speed of the heating-circuit pump, in % (remote control); hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x2f, 0x01, 0x02)
  @inherit(svcr)
  model FbPumpSpeedMax {
    value: percent16;
  }

  /** minimum speed of the heating-circuit pump, in % (remote control); hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x30, 0x01, 0x02)
  @inherit(svcr)
  model FbPumpSpeedMin {
    value: percent16;
  }

  // Raw: the form scales by 0.1 a list of two entries, so 0 and 10 or 0 and 1.
  /** how the speed of the heating-circuit pump is set, raw value (remote control); hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x31, 0x01, 0x02)
  @inherit(svcr)
  model FbPumpSpeedVariant {
    value: SIN;
  }

  /** level outside the heating times: frost protection or setback (remote control); hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x32, 0x01, 0x02)
  @inherit(svcr)
  model FbReducedOperation {
    value: reducedOperation;
  }

  /** minimum hot-water temperature (remote control); hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x33, 0x01, 0x02)
  @inherit(svcr)
  model FbDHWMinTemp {
    value: otemp10;
  }

  /** maximum hot-water temperature (remote control); hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x34, 0x01, 0x02)
  @inherit(svcr)
  model FbDHWMaxTemp {
    value: otemp10;
  }

  /** hot-water mode: 0 by the program, 1 all day, 2 before the heating (remote control); hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x35, 0x01, 0x02)
  @inherit(svcr)
  model FbDHWMode {
    value: SIN;
  }

  /** priority of the hot water loading over the heating circuit (remote control); hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x37, 0x01, 0x02)
  @inherit(svcr)
  model FbDHWLoadingPriority {
    value: DHWOperation;
  }

  /** current day of the screed drying program (remote control); hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x12, 0x0a, 0x02)
  @inherit(svcr)
  model FbScreedDryingDay {
    value: SIN;
  }

  /** floor-drying temperature (remote control); hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x13, 0x0a, 0x02)
  @inherit(svcr)
  model FbFloorDryingTemp {
    value: otemp10;
  }

  // Raw: the index of a list by the form, tenths on a module.
  /** room thermostat function, raw value (remote control); hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x1c, 0x0a, 0x02)
  @inherit(svcr)
  model FbRoomThermostatFunction {
    value: SIN;
  }

  /** heating program 1, Monday slot 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x10, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Mon1 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 1, Monday slot 2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x11, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Mon2 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 1, Monday slot 3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x12, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Mon3 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 1, Tuesday slot 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x20, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Tue1 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 1, Tuesday slot 2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x21, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Tue2 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 1, Tuesday slot 3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x22, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Tue3 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 1, Wednesday slot 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x30, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Wed1 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 1, Wednesday slot 2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x31, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Wed2 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 1, Wednesday slot 3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x32, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Wed3 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 1, Thursday slot 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x40, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Thu1 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 1, Thursday slot 2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x41, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Thu2 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 1, Thursday slot 3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x42, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Thu3 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 1, Friday slot 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x50, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Fri1 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 1, Friday slot 2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x51, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Fri2 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 1, Friday slot 3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x52, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Fri3 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 1, Saturday slot 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x60, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Sat1 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 1, Saturday slot 2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x61, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Sat2 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 1, Saturday slot 3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x62, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Sat3 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 1, Sunday slot 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x70, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Sun1 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 1, Sunday slot 2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x71, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Sun2 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 1, Sunday slot 3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x72, 0x14, 0x02)
  @inherit(svcr)
  model FbHCProgram1Sun3 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 2, Monday slot 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x10, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Mon1 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 2, Monday slot 2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x11, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Mon2 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 2, Monday slot 3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x12, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Mon3 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 2, Tuesday slot 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x20, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Tue1 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 2, Tuesday slot 2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x21, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Tue2 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 2, Tuesday slot 3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x22, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Tue3 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 2, Wednesday slot 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x30, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Wed1 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 2, Wednesday slot 2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x31, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Wed2 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 2, Wednesday slot 3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x32, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Wed3 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 2, Thursday slot 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x40, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Thu1 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 2, Thursday slot 2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x41, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Thu2 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 2, Thursday slot 3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x42, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Thu3 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 2, Friday slot 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x50, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Fri1 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 2, Friday slot 2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x51, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Fri2 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 2, Friday slot 3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x52, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Fri3 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 2, Saturday slot 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x60, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Sat1 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 2, Saturday slot 2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x61, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Sat2 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 2, Saturday slot 3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x62, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Sat3 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 2, Sunday slot 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x70, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Sun1 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 2, Sunday slot 2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x71, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Sun2 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 2, Sunday slot 3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x72, 0x15, 0x02)
  @inherit(svcr)
  model FbHCProgram2Sun3 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 3, Monday slot 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x10, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Mon1 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 3, Monday slot 2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x11, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Mon2 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 3, Monday slot 3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x12, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Mon3 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 3, Tuesday slot 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x20, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Tue1 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 3, Tuesday slot 2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x21, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Tue2 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 3, Tuesday slot 3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x22, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Tue3 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 3, Wednesday slot 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x30, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Wed1 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 3, Wednesday slot 2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x31, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Wed2 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 3, Wednesday slot 3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x32, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Wed3 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 3, Thursday slot 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x40, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Thu1 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 3, Thursday slot 2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x41, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Thu2 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 3, Thursday slot 3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x42, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Thu3 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 3, Friday slot 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x50, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Fri1 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 3, Friday slot 2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x51, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Fri2 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 3, Friday slot 3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x52, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Fri3 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 3, Saturday slot 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x60, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Sat1 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 3, Saturday slot 2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x61, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Sat2 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 3, Saturday slot 3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x62, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Sat3 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 3, Sunday slot 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x70, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Sun1 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 3, Sunday slot 2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x71, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Sun2 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** heating program 3, Sunday slot 3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x72, 0x16, 0x02)
  @inherit(svcr)
  model FbHCProgram3Sun3 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** hot-water program stored in the room unit, Monday slot 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x10, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramMon1 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** hot-water program stored in the room unit, Monday slot 2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x11, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramMon2 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** hot-water program stored in the room unit, Monday slot 3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x12, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramMon3 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** hot-water program stored in the room unit, Tuesday slot 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x20, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramTue1 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** hot-water program stored in the room unit, Tuesday slot 2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x21, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramTue2 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** hot-water program stored in the room unit, Tuesday slot 3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x22, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramTue3 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** hot-water program stored in the room unit, Wednesday slot 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x30, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramWed1 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** hot-water program stored in the room unit, Wednesday slot 2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x31, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramWed2 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** hot-water program stored in the room unit, Wednesday slot 3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x32, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramWed3 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** hot-water program stored in the room unit, Thursday slot 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x40, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramThu1 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** hot-water program stored in the room unit, Thursday slot 2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x41, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramThu2 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** hot-water program stored in the room unit, Thursday slot 3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x42, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramThu3 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** hot-water program stored in the room unit, Friday slot 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x50, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramFri1 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** hot-water program stored in the room unit, Friday slot 2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x51, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramFri2 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** hot-water program stored in the room unit, Friday slot 3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x52, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramFri3 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** hot-water program stored in the room unit, Saturday slot 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x60, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramSat1 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** hot-water program stored in the room unit, Saturday slot 2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x61, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramSat2 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** hot-water program stored in the room unit, Saturday slot 3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x62, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramSat3 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** hot-water program stored in the room unit, Sunday slot 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x70, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramSun1 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** hot-water program stored in the room unit, Sunday slot 2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x71, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramSun2 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** hot-water program stored in the room unit, Sunday slot 3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x72, 0x17, 0x02)
  @inherit(svcr)
  model FbDHWProgramSun3 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** circulation program stored in the room unit, Monday slot 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x10, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramMon1 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** circulation program stored in the room unit, Monday slot 2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x11, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramMon2 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** circulation program stored in the room unit, Monday slot 3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x12, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramMon3 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** circulation program stored in the room unit, Tuesday slot 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x20, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramTue1 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** circulation program stored in the room unit, Tuesday slot 2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x21, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramTue2 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** circulation program stored in the room unit, Tuesday slot 3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x22, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramTue3 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** circulation program stored in the room unit, Wednesday slot 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x30, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramWed1 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** circulation program stored in the room unit, Wednesday slot 2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x31, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramWed2 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** circulation program stored in the room unit, Wednesday slot 3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x32, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramWed3 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** circulation program stored in the room unit, Thursday slot 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x40, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramThu1 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** circulation program stored in the room unit, Thursday slot 2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x41, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramThu2 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** circulation program stored in the room unit, Thursday slot 3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x42, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramThu3 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** circulation program stored in the room unit, Friday slot 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x50, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramFri1 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** circulation program stored in the room unit, Friday slot 2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x51, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramFri2 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** circulation program stored in the room unit, Friday slot 3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x52, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramFri3 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** circulation program stored in the room unit, Saturday slot 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x60, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramSat1 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** circulation program stored in the room unit, Saturday slot 2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x61, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramSat2 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** circulation program stored in the room unit, Saturday slot 3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x62, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramSat3 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** circulation program stored in the room unit, Sunday slot 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x70, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramSun1 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** circulation program stored in the room unit, Sunday slot 2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x71, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramSun2 {
    ...Wolf.SwitchTimesStartFirst;
  }

  /** circulation program stored in the room unit, Sunday slot 3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @ext(0x72, 0x1a, 0x02)
  @inherit(svcr)
  model FbCircProgramSun3 {
    ...Wolf.SwitchTimesStartFirst;
  }
}

// Write side of the settings each unit of circuits 1 to 3 was seen to take. The room unit acknowledges a
// write from any master but takes the value only from source address 0xff (`write -s ff`).
namespace Room_write_inc {
  /** normal room temperature setpoint */
  @wcrc(0x05, 0x00)
  @inherit(crcw)
  model RoomNormalTemp {
    ...Room_circuit_inc.RoomNormalTemp;
  }

  /** steepness of the heating curve */
  @wcrc(0x0e, 0x01)
  @inherit(crcw)
  model GradientCurve {
    ...Room_circuit_inc.GradientCurve;
  }

  /** outside temperature of the summer / winter changeover; -40.0 = off */
  @wcrc(0x16, 0x01)
  @inherit(crcw)
  model SummerWinterChangeOverTemp {
    ...Room_changeover_inc.SummerWinterChangeOverTemp;
  }

  /** maximum flow temperature */
  @wcrc(0x28, 0x00)
  @inherit(crcwi)
  model SupplyMaxTemp {
    ...Room_inc.SupplyMaxTemp;
  }

  /** minimum flow temperature */
  @wcrc(0x2b, 0x01)
  @inherit(crcwi)
  model SupplyMinTemp {
    ...Room_inc.SupplyMinTemp;
  }

  /** configured hot water setpoint */
  @wcrc(0x13, 0x00)
  @inherit(crcw)
  model DHWSetpoint {
    ...Room_inc.DHWSetpoint;
  }

  /** temperature level during a holiday period */
  @wcrc(0x3d, 0x01)
  @inherit(crcw)
  model HolidayTempLevel {
    ...Room_inc.HolidayTempLevel;
  }

  /** control variation of the heating circuit (parameter 315) */
  @wcrc(0x41, 0x01)
  @inherit(crcwi)
  model ControlVariation {
    ...Room_inc.ControlVariation;
  }

  /** day of the month on which the holiday period starts */
  @wcrc(0x1b, 0x01)
  @inherit(crcw)
  model HolidayStartDay {
    ...Room_plain_inc.HolidayStartDay;
  }

  /** month in which the holiday period starts */
  @wcrc(0x1c, 0x01)
  @inherit(crcw)
  model HolidayStartMonth {
    ...Room_plain_inc.HolidayStartMonth;
  }

  /** year of the start date of the holiday period, two digits; 0 = no period */
  @wcrc(0x1d, 0x01)
  @inherit(crcw)
  model HolidayStartYear {
    ...Room_plain_inc.HolidayStartYear;
  }

  /** day of the month on which the holiday period ends */
  @wcrc(0x1e, 0x01)
  @inherit(crcw)
  model HolidayEndDay {
    ...Room_plain_inc.HolidayEndDay;
  }

  /** month in which the holiday period ends */
  @wcrc(0x1f, 0x01)
  @inherit(crcw)
  model HolidayEndMonth {
    ...Room_plain_inc.HolidayEndMonth;
  }

  /** year of the end date of the holiday period, two digits; 0 = no period */
  @wcrc(0x20, 0x01)
  @inherit(crcw)
  model HolidayEndYear {
    ...Room_plain_inc.HolidayEndYear;
  }

  /** lead time of the optimised switch-on, in minutes (steps of 15); 0 = off */
  @wcrc(0x10, 0x01)
  @inherit(crcwi)
  model SwitchOnRuntime {
    ...Room_inc.SwitchOnRuntime;
  }

  /** outside temperature below which the frost protection starts; 1.0 = off */
  @wcrc(0xbe, 0x02)
  @inherit(crcwi)
  model FrostProtectionLimitTemp {
    ...Room_plain_inc.FrostProtectionLimitTemp;
  }

  /** boiler boost offset: added to the flow setpoint for the demand to the heat source */
  @wcrc(0x11, 0x01)
  @inherit(crcwi)
  model BoilerMCBoostTemp {
    ...Room_inc.BoilerMCBoostTemp;
  }
}

// Write side of a unit with its own store (35 and f5): setback, frost protection, programs.
namespace Room_own_write_inc {
  /** setback room temperature setpoint */
  @wcrc(0x08, 0x00)
  @inherit(crcw)
  model RoomSetbackTemp {
    ...Room_level_inc.RoomSetbackTemp;
  }

  /** room temperature setpoint of the frost protection */
  @wcrc(0x14, 0x0a)
  @inherit(crcw)
  model RoomFrostProtectionTemp {
    ...Room_level_inc.RoomFrostProtectionTemp;
  }

  /** heating program 1, Monday slot 1 */
  @wcrc(0x10, 0x14)
  model HCProgram1Mon1 is Wolf.SwitchTimesWrite;

  /** heating program 1, Monday slot 2 */
  @wcrc(0x11, 0x14)
  model HCProgram1Mon2 is Wolf.SwitchTimesWrite;

  /** heating program 1, Monday slot 3 */
  @wcrc(0x12, 0x14)
  model HCProgram1Mon3 is Wolf.SwitchTimesWrite;

  /** heating program 1, Tuesday slot 1 */
  @wcrc(0x20, 0x14)
  model HCProgram1Tue1 is Wolf.SwitchTimesWrite;

  /** heating program 1, Tuesday slot 2 */
  @wcrc(0x21, 0x14)
  model HCProgram1Tue2 is Wolf.SwitchTimesWrite;

  /** heating program 1, Tuesday slot 3 */
  @wcrc(0x22, 0x14)
  model HCProgram1Tue3 is Wolf.SwitchTimesWrite;

  /** heating program 1, Wednesday slot 1 */
  @wcrc(0x30, 0x14)
  model HCProgram1Wed1 is Wolf.SwitchTimesWrite;

  /** heating program 1, Wednesday slot 2 */
  @wcrc(0x31, 0x14)
  model HCProgram1Wed2 is Wolf.SwitchTimesWrite;

  /** heating program 1, Wednesday slot 3 */
  @wcrc(0x32, 0x14)
  model HCProgram1Wed3 is Wolf.SwitchTimesWrite;

  /** heating program 1, Thursday slot 1 */
  @wcrc(0x40, 0x14)
  model HCProgram1Thu1 is Wolf.SwitchTimesWrite;

  /** heating program 1, Thursday slot 2 */
  @wcrc(0x41, 0x14)
  model HCProgram1Thu2 is Wolf.SwitchTimesWrite;

  /** heating program 1, Thursday slot 3 */
  @wcrc(0x42, 0x14)
  model HCProgram1Thu3 is Wolf.SwitchTimesWrite;

  /** heating program 1, Friday slot 1 */
  @wcrc(0x50, 0x14)
  model HCProgram1Fri1 is Wolf.SwitchTimesWrite;

  /** heating program 1, Friday slot 2 */
  @wcrc(0x51, 0x14)
  model HCProgram1Fri2 is Wolf.SwitchTimesWrite;

  /** heating program 1, Friday slot 3 */
  @wcrc(0x52, 0x14)
  model HCProgram1Fri3 is Wolf.SwitchTimesWrite;

  /** heating program 1, Saturday slot 1 */
  @wcrc(0x60, 0x14)
  model HCProgram1Sat1 is Wolf.SwitchTimesWrite;

  /** heating program 1, Saturday slot 2 */
  @wcrc(0x61, 0x14)
  model HCProgram1Sat2 is Wolf.SwitchTimesWrite;

  /** heating program 1, Saturday slot 3 */
  @wcrc(0x62, 0x14)
  model HCProgram1Sat3 is Wolf.SwitchTimesWrite;

  /** heating program 1, Sunday slot 1 */
  @wcrc(0x70, 0x14)
  model HCProgram1Sun1 is Wolf.SwitchTimesWrite;

  /** heating program 1, Sunday slot 2 */
  @wcrc(0x71, 0x14)
  model HCProgram1Sun2 is Wolf.SwitchTimesWrite;

  /** heating program 1, Sunday slot 3 */
  @wcrc(0x72, 0x14)
  model HCProgram1Sun3 is Wolf.SwitchTimesWrite;

  /** heating program 2, Monday slot 1 */
  @wcrc(0x10, 0x15)
  model HCProgram2Mon1 is Wolf.SwitchTimesWrite;

  /** heating program 2, Monday slot 2 */
  @wcrc(0x11, 0x15)
  model HCProgram2Mon2 is Wolf.SwitchTimesWrite;

  /** heating program 2, Monday slot 3 */
  @wcrc(0x12, 0x15)
  model HCProgram2Mon3 is Wolf.SwitchTimesWrite;

  /** heating program 2, Tuesday slot 1 */
  @wcrc(0x20, 0x15)
  model HCProgram2Tue1 is Wolf.SwitchTimesWrite;

  /** heating program 2, Tuesday slot 2 */
  @wcrc(0x21, 0x15)
  model HCProgram2Tue2 is Wolf.SwitchTimesWrite;

  /** heating program 2, Tuesday slot 3 */
  @wcrc(0x22, 0x15)
  model HCProgram2Tue3 is Wolf.SwitchTimesWrite;

  /** heating program 2, Wednesday slot 1 */
  @wcrc(0x30, 0x15)
  model HCProgram2Wed1 is Wolf.SwitchTimesWrite;

  /** heating program 2, Wednesday slot 2 */
  @wcrc(0x31, 0x15)
  model HCProgram2Wed2 is Wolf.SwitchTimesWrite;

  /** heating program 2, Wednesday slot 3 */
  @wcrc(0x32, 0x15)
  model HCProgram2Wed3 is Wolf.SwitchTimesWrite;

  /** heating program 2, Thursday slot 1 */
  @wcrc(0x40, 0x15)
  model HCProgram2Thu1 is Wolf.SwitchTimesWrite;

  /** heating program 2, Thursday slot 2 */
  @wcrc(0x41, 0x15)
  model HCProgram2Thu2 is Wolf.SwitchTimesWrite;

  /** heating program 2, Thursday slot 3 */
  @wcrc(0x42, 0x15)
  model HCProgram2Thu3 is Wolf.SwitchTimesWrite;

  /** heating program 2, Friday slot 1 */
  @wcrc(0x50, 0x15)
  model HCProgram2Fri1 is Wolf.SwitchTimesWrite;

  /** heating program 2, Friday slot 2 */
  @wcrc(0x51, 0x15)
  model HCProgram2Fri2 is Wolf.SwitchTimesWrite;

  /** heating program 2, Friday slot 3 */
  @wcrc(0x52, 0x15)
  model HCProgram2Fri3 is Wolf.SwitchTimesWrite;

  /** heating program 2, Saturday slot 1 */
  @wcrc(0x60, 0x15)
  model HCProgram2Sat1 is Wolf.SwitchTimesWrite;

  /** heating program 2, Saturday slot 2 */
  @wcrc(0x61, 0x15)
  model HCProgram2Sat2 is Wolf.SwitchTimesWrite;

  /** heating program 2, Saturday slot 3 */
  @wcrc(0x62, 0x15)
  model HCProgram2Sat3 is Wolf.SwitchTimesWrite;

  /** heating program 2, Sunday slot 1 */
  @wcrc(0x70, 0x15)
  model HCProgram2Sun1 is Wolf.SwitchTimesWrite;

  /** heating program 2, Sunday slot 2 */
  @wcrc(0x71, 0x15)
  model HCProgram2Sun2 is Wolf.SwitchTimesWrite;

  /** heating program 2, Sunday slot 3 */
  @wcrc(0x72, 0x15)
  model HCProgram2Sun3 is Wolf.SwitchTimesWrite;

  /** heating program 3, Monday slot 1 */
  @wcrc(0x10, 0x16)
  model HCProgram3Mon1 is Wolf.SwitchTimesWrite;

  /** heating program 3, Monday slot 2 */
  @wcrc(0x11, 0x16)
  model HCProgram3Mon2 is Wolf.SwitchTimesWrite;

  /** heating program 3, Monday slot 3 */
  @wcrc(0x12, 0x16)
  model HCProgram3Mon3 is Wolf.SwitchTimesWrite;

  /** heating program 3, Tuesday slot 1 */
  @wcrc(0x20, 0x16)
  model HCProgram3Tue1 is Wolf.SwitchTimesWrite;

  /** heating program 3, Tuesday slot 2 */
  @wcrc(0x21, 0x16)
  model HCProgram3Tue2 is Wolf.SwitchTimesWrite;

  /** heating program 3, Tuesday slot 3 */
  @wcrc(0x22, 0x16)
  model HCProgram3Tue3 is Wolf.SwitchTimesWrite;

  /** heating program 3, Wednesday slot 1 */
  @wcrc(0x30, 0x16)
  model HCProgram3Wed1 is Wolf.SwitchTimesWrite;

  /** heating program 3, Wednesday slot 2 */
  @wcrc(0x31, 0x16)
  model HCProgram3Wed2 is Wolf.SwitchTimesWrite;

  /** heating program 3, Wednesday slot 3 */
  @wcrc(0x32, 0x16)
  model HCProgram3Wed3 is Wolf.SwitchTimesWrite;

  /** heating program 3, Thursday slot 1 */
  @wcrc(0x40, 0x16)
  model HCProgram3Thu1 is Wolf.SwitchTimesWrite;

  /** heating program 3, Thursday slot 2 */
  @wcrc(0x41, 0x16)
  model HCProgram3Thu2 is Wolf.SwitchTimesWrite;

  /** heating program 3, Thursday slot 3 */
  @wcrc(0x42, 0x16)
  model HCProgram3Thu3 is Wolf.SwitchTimesWrite;

  /** heating program 3, Friday slot 1 */
  @wcrc(0x50, 0x16)
  model HCProgram3Fri1 is Wolf.SwitchTimesWrite;

  /** heating program 3, Friday slot 2 */
  @wcrc(0x51, 0x16)
  model HCProgram3Fri2 is Wolf.SwitchTimesWrite;

  /** heating program 3, Friday slot 3 */
  @wcrc(0x52, 0x16)
  model HCProgram3Fri3 is Wolf.SwitchTimesWrite;

  /** heating program 3, Saturday slot 1 */
  @wcrc(0x60, 0x16)
  model HCProgram3Sat1 is Wolf.SwitchTimesWrite;

  /** heating program 3, Saturday slot 2 */
  @wcrc(0x61, 0x16)
  model HCProgram3Sat2 is Wolf.SwitchTimesWrite;

  /** heating program 3, Saturday slot 3 */
  @wcrc(0x62, 0x16)
  model HCProgram3Sat3 is Wolf.SwitchTimesWrite;

  /** heating program 3, Sunday slot 1 */
  @wcrc(0x70, 0x16)
  model HCProgram3Sun1 is Wolf.SwitchTimesWrite;

  /** heating program 3, Sunday slot 2 */
  @wcrc(0x71, 0x16)
  model HCProgram3Sun2 is Wolf.SwitchTimesWrite;

  /** heating program 3, Sunday slot 3 */
  @wcrc(0x72, 0x16)
  model HCProgram3Sun3 is Wolf.SwitchTimesWrite;

  /** hot-water program stored in the room unit, Monday slot 1 */
  @wcrc(0x10, 0x17)
  model DHWProgramMon1 is Wolf.SwitchTimesWrite;

  /** hot-water program stored in the room unit, Monday slot 2 */
  @wcrc(0x11, 0x17)
  model DHWProgramMon2 is Wolf.SwitchTimesWrite;

  /** hot-water program stored in the room unit, Monday slot 3 */
  @wcrc(0x12, 0x17)
  model DHWProgramMon3 is Wolf.SwitchTimesWrite;

  /** hot-water program stored in the room unit, Tuesday slot 1 */
  @wcrc(0x20, 0x17)
  model DHWProgramTue1 is Wolf.SwitchTimesWrite;

  /** hot-water program stored in the room unit, Tuesday slot 2 */
  @wcrc(0x21, 0x17)
  model DHWProgramTue2 is Wolf.SwitchTimesWrite;

  /** hot-water program stored in the room unit, Tuesday slot 3 */
  @wcrc(0x22, 0x17)
  model DHWProgramTue3 is Wolf.SwitchTimesWrite;

  /** hot-water program stored in the room unit, Wednesday slot 1 */
  @wcrc(0x30, 0x17)
  model DHWProgramWed1 is Wolf.SwitchTimesWrite;

  /** hot-water program stored in the room unit, Wednesday slot 2 */
  @wcrc(0x31, 0x17)
  model DHWProgramWed2 is Wolf.SwitchTimesWrite;

  /** hot-water program stored in the room unit, Wednesday slot 3 */
  @wcrc(0x32, 0x17)
  model DHWProgramWed3 is Wolf.SwitchTimesWrite;

  /** hot-water program stored in the room unit, Thursday slot 1 */
  @wcrc(0x40, 0x17)
  model DHWProgramThu1 is Wolf.SwitchTimesWrite;

  /** hot-water program stored in the room unit, Thursday slot 2 */
  @wcrc(0x41, 0x17)
  model DHWProgramThu2 is Wolf.SwitchTimesWrite;

  /** hot-water program stored in the room unit, Thursday slot 3 */
  @wcrc(0x42, 0x17)
  model DHWProgramThu3 is Wolf.SwitchTimesWrite;

  /** hot-water program stored in the room unit, Friday slot 1 */
  @wcrc(0x50, 0x17)
  model DHWProgramFri1 is Wolf.SwitchTimesWrite;

  /** hot-water program stored in the room unit, Friday slot 2 */
  @wcrc(0x51, 0x17)
  model DHWProgramFri2 is Wolf.SwitchTimesWrite;

  /** hot-water program stored in the room unit, Friday slot 3 */
  @wcrc(0x52, 0x17)
  model DHWProgramFri3 is Wolf.SwitchTimesWrite;

  /** hot-water program stored in the room unit, Saturday slot 1 */
  @wcrc(0x60, 0x17)
  model DHWProgramSat1 is Wolf.SwitchTimesWrite;

  /** hot-water program stored in the room unit, Saturday slot 2 */
  @wcrc(0x61, 0x17)
  model DHWProgramSat2 is Wolf.SwitchTimesWrite;

  /** hot-water program stored in the room unit, Saturday slot 3 */
  @wcrc(0x62, 0x17)
  model DHWProgramSat3 is Wolf.SwitchTimesWrite;

  /** hot-water program stored in the room unit, Sunday slot 1 */
  @wcrc(0x70, 0x17)
  model DHWProgramSun1 is Wolf.SwitchTimesWrite;

  /** hot-water program stored in the room unit, Sunday slot 2 */
  @wcrc(0x71, 0x17)
  model DHWProgramSun2 is Wolf.SwitchTimesWrite;

  /** hot-water program stored in the room unit, Sunday slot 3 */
  @wcrc(0x72, 0x17)
  model DHWProgramSun3 is Wolf.SwitchTimesWrite;

  /** circulation program stored in the room unit, Monday slot 1 */
  @wcrc(0x10, 0x1a)
  model CircProgramMon1 is Wolf.SwitchTimesWrite;

  /** circulation program stored in the room unit, Monday slot 2 */
  @wcrc(0x11, 0x1a)
  model CircProgramMon2 is Wolf.SwitchTimesWrite;

  /** circulation program stored in the room unit, Monday slot 3 */
  @wcrc(0x12, 0x1a)
  model CircProgramMon3 is Wolf.SwitchTimesWrite;

  /** circulation program stored in the room unit, Tuesday slot 1 */
  @wcrc(0x20, 0x1a)
  model CircProgramTue1 is Wolf.SwitchTimesWrite;

  /** circulation program stored in the room unit, Tuesday slot 2 */
  @wcrc(0x21, 0x1a)
  model CircProgramTue2 is Wolf.SwitchTimesWrite;

  /** circulation program stored in the room unit, Tuesday slot 3 */
  @wcrc(0x22, 0x1a)
  model CircProgramTue3 is Wolf.SwitchTimesWrite;

  /** circulation program stored in the room unit, Wednesday slot 1 */
  @wcrc(0x30, 0x1a)
  model CircProgramWed1 is Wolf.SwitchTimesWrite;

  /** circulation program stored in the room unit, Wednesday slot 2 */
  @wcrc(0x31, 0x1a)
  model CircProgramWed2 is Wolf.SwitchTimesWrite;

  /** circulation program stored in the room unit, Wednesday slot 3 */
  @wcrc(0x32, 0x1a)
  model CircProgramWed3 is Wolf.SwitchTimesWrite;

  /** circulation program stored in the room unit, Thursday slot 1 */
  @wcrc(0x40, 0x1a)
  model CircProgramThu1 is Wolf.SwitchTimesWrite;

  /** circulation program stored in the room unit, Thursday slot 2 */
  @wcrc(0x41, 0x1a)
  model CircProgramThu2 is Wolf.SwitchTimesWrite;

  /** circulation program stored in the room unit, Thursday slot 3 */
  @wcrc(0x42, 0x1a)
  model CircProgramThu3 is Wolf.SwitchTimesWrite;

  /** circulation program stored in the room unit, Friday slot 1 */
  @wcrc(0x50, 0x1a)
  model CircProgramFri1 is Wolf.SwitchTimesWrite;

  /** circulation program stored in the room unit, Friday slot 2 */
  @wcrc(0x51, 0x1a)
  model CircProgramFri2 is Wolf.SwitchTimesWrite;

  /** circulation program stored in the room unit, Friday slot 3 */
  @wcrc(0x52, 0x1a)
  model CircProgramFri3 is Wolf.SwitchTimesWrite;

  /** circulation program stored in the room unit, Saturday slot 1 */
  @wcrc(0x60, 0x1a)
  model CircProgramSat1 is Wolf.SwitchTimesWrite;

  /** circulation program stored in the room unit, Saturday slot 2 */
  @wcrc(0x61, 0x1a)
  model CircProgramSat2 is Wolf.SwitchTimesWrite;

  /** circulation program stored in the room unit, Saturday slot 3 */
  @wcrc(0x62, 0x1a)
  model CircProgramSat3 is Wolf.SwitchTimesWrite;

  /** circulation program stored in the room unit, Sunday slot 1 */
  @wcrc(0x70, 0x1a)
  model CircProgramSun1 is Wolf.SwitchTimesWrite;

  /** circulation program stored in the room unit, Sunday slot 2 */
  @wcrc(0x71, 0x1a)
  model CircProgramSun2 is Wolf.SwitchTimesWrite;

  /** circulation program stored in the room unit, Sunday slot 3 */
  @wcrc(0x72, 0x1a)
  model CircProgramSun3 is Wolf.SwitchTimesWrite;
}

// Write side of settings tested on the room units of circuits 1 and 3 (evidence write-tests-2026-12-27,
// write-tests-2-2026-12-27, write-tests-3-2026-12-27, write-tests-4-2026-12-28); the read side is in the parts above, without a range: ebusd
// refuses a write outside it, and the read still shows whatever the unit holds. Not for the address of circuit 2 (75): there
// the unit answers most of them from the store of circuit 1.
namespace Room_setting_write_inc {
  // The choices of the panel (83277704 p. 16), not the BoilerStandby of the read list. After Standby and back, the unit held 0
  // in both years of its holiday period, day and month kept: the period is gone (evidence write-tests-2-2026-12-27, no. 53).
  /** operating mode; after Standby and back the years of the holiday dates are 0 */
  @wcrc(0x12, 0x01)
  @inherit(crcw)
  model OperatingMode {
    value: operatingModeWritten;
  }

  // 8.0 to 85.0, at most the hot-water setpoint, as in the vendor form; the user manual prints 8.0 to 50.0 (83277704 p. 37).
  /** reduced hot-water setpoint */
  @wcrc(0x8a, 0x02)
  @inherit(crcw)
  model DHWSetbackTemp {
    @minValue(8)
    @maxValue(85)
    @step(0.5)
    value: otemp10;
  }

  // -10.0 to -1.0, from the vendor form and the manual (83277504 p. 86), as on the heating modules. 35 and 75 keep one value.
  /** hot-water switching differential (P602), below the setpoint */
  @wcrc(0x40, 0x01)
  @inherit(crcwi)
  model DHWSwitchDiff {
    @minValue(-10)
    @maxValue(-1)
    @step(0.5)
    value: diff10;
  }

  // The reduced hot-water setpoint to 80.0, as in the vendor form; the manual prints 40.0 to 80.0 (83277504 p. 86).
  /** maximum hot-water temperature */
  @wcrc(0x81, 0x01)
  @inherit(crcwi)
  model DHWMaxTemp {
    @minValue(8)
    @maxValue(80)
    @step(0.5)
    value: otemp10;
  }

  /** start time of the legionella protection (P607), in quarter hours since midnight */
  @wcrc(0xf4, 0xfd)
  @inherit(crcwi)
  model LegionellaStartTime {
    value: TTQ;
    @maxLength(1) ign: IGN;
  }

  /** solar recovery during the legionella protection */
  @wcrc(0xf1, 0x13)
  @inherit(crcwi)
  model LegionellaSolar {
    value: onoff16;
  }

  // The steps of the vendor form; the same range in the manual (83277504 p. 66).
  /** delay WTC, in seconds */
  @wcrc(0x14, 0x06)
  @inherit(crcwi)
  model WTCDelay {
    @minValue(0)
    @maxValue(240)
    @step(10)
    value: seconds16;
  }

  /** reduced periods: frost protection or setback (parameter 501) */
  @wcrc(0x32, 0x01)
  @inherit(crcwi)
  model ReducedOperation {
    value: reducedOperation;
  }

  // P401, the three choices of the vendor form. 35 and 75 keep one value (evidence write-tests-3-2026-12-27).
  /** function of input H1 of the room unit; with the contact closed a change acts within seconds, and 0 holds the circuit at frost protection */
  @wcrc(0x5b, 0x0a)
  @inherit(crcwi)
  model InputH1Function {
    value: roomUnitInputH1Function;
  }

  /** building construction, heavy or light (parameter 504) */
  @wcrc(0x28, 0x01)
  @inherit(crcwi)
  model BuildingConstruction {
    value: buildingConstruction;
  }

  /** circulation pump during the legionella protection of a room unit */
  @wcrc(0xf3, 0x13)
  @inherit(crcwi)
  model CircWithLegionella {
    value: onoff16;
  }

  // Off and the seven days. The panel and the vendor form also offer "daily" (83277504 p. 89), whose number no unit has shown.
  /** day of the legionella protection */
  @wcrc(0x01, 0x01)
  @inherit(crcwi)
  model DHWLegionellaDay {
    value: legionellaDay;
  }

  // 0:30 to 20:00 minutes in steps of 15 s, from the manual (83277504 p. 94) and the list of the vendor form. The system
  // manager's own setting of this name starts at 180 and goes by whole minutes.
  /** running time of the circulation pump during the legionella protection and at the start of a hot-water push */
  @wcrc(0xb1, 0x09)
  @inherit(crcwi)
  model LegionellaCirculationTime {
    @minValue(30)
    @maxValue(1200)
    @step(15)
    value: seconds16;
  }

  // The reduced hot-water setpoint to 80.0, as in the vendor form; the manual prints 40.0 to 80.0 (83277504 p. 91).
  /** hot water setpoint of the legionella protection */
  @wcrc(0x87, 0x05)
  @inherit(crcwi)
  model LegionellaSetpoint {
    @minValue(8)
    @maxValue(80)
    @step(0.5)
    value: otemp10;
  }

  // P153 and P154. Written: 1 to 31; the empty first entry of the vendor form (0) is not. On the panel these are on the user level, but
  // only of the unit that sends the time to the others (83277704 p. 40); written at the level install, as on the system manager.
  /** day of the start of summer time */
  @wcrc(0xde, 0xfd)
  @inherit(crcwi)
  model SummerTimeStartDay {
    @minValue(1)
    @maxValue(31)
    value: SIN;
  }

  /** month of the start of summer time */
  @wcrc(0xdf, 0xfd)
  @inherit(crcwi)
  model SummerTimeStartMonth {
    value: month;
  }

  // As the day of the start.
  /** day of the end of summer time */
  @wcrc(0xe0, 0xfd)
  @inherit(crcwi)
  model SummerTimeEndDay {
    @minValue(1)
    @maxValue(31)
    value: SIN;
  }

  /** month of the end of summer time */
  @wcrc(0xe1, 0xfd)
  @inherit(crcwi)
  model SummerTimeEndMonth {
    value: month;
  }
}

// Written on the addresses of circuits 1, 2 and 3 (evidence write-tests-2-2026-12-27 and write-tests-3-2026-12-27): each keeps
// its own value, 35 and 75 too.
namespace Room_loading_write_inc {
  // The three choices of the panel (83277504 p. 59), which hides the setting for a direct circuit.
  /** priority of the hot water loading over the heating circuit */
  @wcrc(0x23, 0x00)
  @inherit(crcwi)
  model DHWLoadingPriority {
    value: DHWOperation;
  }

  // P313 and P314, the six types of the panel and the vendor form. After a change and the way back the slope read the factory
  // value of the restored type on the three circuits, and on one the maximum flow temperature had gone from 75.0 to 65.0: read
  // both before, write them again when the type goes back, set values that fit the new type when it stays. A floor type limits
  // that maximum to 50 (83277504 p. 48); none was tried on a unit.
  /** heating circuit type; a change resets the slope and can change the maximum flow temperature (50 °C at most for a floor type): check both afterwards */
  @wcrc(0x73, 0x09)
  @inherit(crcwi)
  model HeatingCircuitType {
    value: circuitType;
  }
}
