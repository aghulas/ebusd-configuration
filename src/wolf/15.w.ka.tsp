import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";
import "./hypotheses_inc.tsp";

using Ebus;
using Ebus.Num;
using Ebus.Dtm;
using Ebus.Str;

namespace Wolf;

enum _DHWOperation {
  Priority: 0x00,
  Sliding: 0x01,
  Parallel: 0x02,
}

// Parameter "DHW operation" of the vendor. 2 is Parallel, by the vendor tool's screen beside two room units (evidence
// register-survey-findings); 1 (Sliding) by the vendor form, written to three room units and read back (write-tests-2-2026-12-27).
/** hot water loading with priority over the heating circuit, in parallel with it, or sliding */
@values(_DHWOperation)
scalar DHWOperation extends SIN;

enum _DHWOperationWritten {
  Priority: 0x00,
  Parallel: 0x02,
}

/** priority of the hot water loading over the heating circuit */
@values(_DHWOperationWritten)
scalar DHWOperationWritten extends SIN;

/** boiler load in whole percent, two bytes */
@unit("%")
@maxValue(100)
scalar loadPercent extends SIN;

enum _outputFunction {
  Fault: 0,
  DHWPump: 1,
  CirculationPump: 2,
  FeedPump: 3,
  NeutralisationPump: 4,
}

// Value lists of the vendor service tool's system-manager form (evidence
// ebusd-test-session-2026-12-18 of the workbench). MFA 1 and VA list 0 to 3, MFA 2 also 4.
/** function of a configurable output of the system manager */
@values(_outputFunction)
scalar outputFunction extends SIN;

enum _outputFunctionWritten {
  Fault: 0,
  DHWPump: 1,
  CirculationPump: 2,
  FeedPump: 3,
}

// The list of MFA 1 and VA, for their write lines; the read keeps every entry.
/** function of a configurable output of the system manager */
@values(_outputFunctionWritten)
scalar outputFunctionWritten extends SIN;

// Three of the four entries of the vendor form for the manager; the fourth is the standby of the boiler, 20. The names are
// those of the read list, which the heating circuits share.
enum _managerModeWritten {
  Standby: 1,
  HolidaySummer: 5,
  HeatingProgram1: 11,
}

/** operating mode of the system manager */
@values(_managerModeWritten)
scalar managerModeWritten extends SIN;

// The list of the WCM-KA 2.0 and 3.0. The first WCM-KA has no standby of the boilers alone: its
// list is 2 SystemStandby, 3 SpecialLevel. The 3.0 adds BoilerLock: a closed contact locks every
// boiler and the manager shows 149 (83258404 p. 75). Its number is that of the vendor tool, which
// showed 5 as this choice on a simulated bus; no manager has answered it (evidence
// vendor-tool-simulated-settings-2026-12-27).
enum _inputH1Function {
  HeatingRelease: 0,
  DHWRelease: 1,
  BoilerStandby: 2,
  SystemStandby: 3,
  SpecialLevel: 4,
  BoilerLock: 5,
}

/** function of the H1 input of the system manager */
@values(_inputH1Function)
scalar inputH1Function extends SIN;

enum _inputN1Signal {
  Voltage2To10: 0,
  Current4To20: 1,
}

/** signal of the N1 analogue input: 2 to 10 V or 4 to 20 mA */
@values(_inputN1Signal)
scalar inputN1Signal extends SIN;

enum _sequenceChange {
  Sequence1: 0,
  Sequence2: 1,
  ByTime: 2,
  ByLoad: 3,
}

/** how the cascade changes the boiler sequence */
@values(_sequenceChange)
scalar sequenceChange extends SIN;

// The register-read template (crcr / CrcRead) and otemp10 are shared from wtc_inc.tsp.

@zz(0x15) // system manager (KA)
namespace ka {
  // Hypotheses (hypotheses/records.toml of the workbench, h006 to h010, h012): read-only messages
  // whose meaning comes from the vendor service tool's forms, not from a display comparison.
  // Level NOT_YET_CONFIRMED: hidden from a client without that level.

  // Raw 11 is shown as "Automatic" by the vendor's service tool on this device, and 0, 1, 5, 11
  // and 20 as service, standby, summer, automatic and standby WTC on its simulator. A real manager took
  // 5 and 11; with 5 the setpoints of the three heating circuits read 5.0 (evidence write-tests-3-2026-12-27).
  // Written: 1, 5 and 11, not service (0) nor the standby of the boiler (20). No write of 1 to a manager is on record.
  /** operating mode of the system manager, in the list of the heating circuits: 11 (HeatingProgram1) is its automatic mode; 5 (HolidaySummer), summer, stops the heating of all circuits; 1 (Standby) was not tried on a manager */
  @wcrc(0x12, 0x01)
  @inherit(crcr, crcwi)
  @Ebus.example("value HeatingProgram1", "50 22 09 12 01", "0b 00")
  model OperatingMode {
    @in(false)
    value: operatingMode;

    @out(true)
    Value: managerModeWritten;
  }

  // Both states shown and written by the vendor tool on the simulator, 0 answered by real devices
  // (evidence legionella-solar-circulation-2026-12-25).
  /** solar recovery during the legionella protection */
  @wcrc(0xf1, 0x13)
  @inherit(crcr, crcwi)
  model LegionellaSolar {
    value: onoff16;
  }

  /** buffer temperature at the top, -100.0 when no sensor is fitted; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model BufferTopTemp is Wolf.HcBufferTopTemp;

  /** buffer temperature at the bottom, -100.0 when no sensor is fitted; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model BufferBottomTemp is Wolf.HcBufferBottomTemp;

  /** control voltage at input N1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model InputN1Voltage is Wolf.HcInputN1Voltage;

  /** control current at input N1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model InputN1Current is Wolf.HcInputN1Current;

  /** state of input H1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model InputH1State is Wolf.HcInputH1State;

  /** state of the multifunction output MFA 2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model OutputMFA2State is Wolf.HcOutputMFA2State;

  // Status each boiler sends to the cascade master (ZZ 0x10, the master address of this
  // device). ebusd loads a file for a scanned slave address only, hence these messages are here.

  /** passive, sent by the first boiler */
  @passive
  @qq(0x03)
  @zz(0x10)
  model up1 {}

  /** passive, sent by the second boiler */
  @passive
  @qq(0x13)
  @zz(0x10)
  model up2 {}

  /** status of the first boiler */
  @inherit(up1)
  @Ebus.example(
    "operatingphase BurnerInOperation, outsidetemp 11.0, outsideweightedtemp 11.3",
    "50 0a 01 06 7f 62 33 7c ff ff 00 0b 4d 0b ff"
  )
  model Boiler1Status is Wolf.Status;

  /** burner load of the first boiler */
  @inherit(up1)
  @Ebus.example("currentload 54, minload 23, maxload 100", "05 04 36 17 64")
  model Boiler1Power is Power;

  /** status of the second boiler */
  @inherit(up2)
  model Boiler2Status is Wolf.Status;

  /** burner load of the second boiler */
  @inherit(up2)
  model Boiler2Power is Power;

  // Boilers C and D (masters 0x33 and 0x73): the telegrams of the first two, by the address tables. None is on
  // record. Available only where the boiler answered the scan. Evidence: mixed-cascades.

  /** status of the third boiler */
  @passive
  @qq(0x33)
  @zz(0x10)
  @conditionExt(Id.Id.mf, 0x38, "80")
  model Boiler3Status is Wolf.Status;

  /** burner load of the third boiler */
  @passive
  @qq(0x33)
  @zz(0x10)
  @conditionExt(Id.Id.mf, 0x38, "80")
  model Boiler3Power is Power;

  /** status of the fourth boiler */
  @passive
  @qq(0x73)
  @zz(0x10)
  @conditionExt(Id.Id.mf, 0x78, "80")
  model Boiler4Status is Wolf.Status;

  /** burner load of the fourth boiler */
  @passive
  @qq(0x73)
  @zz(0x10)
  @conditionExt(Id.Id.mf, 0x78, "80")
  model Boiler4Power is Power;

  /** error status, 0 when no error is pending */
  @ext(0x5c, 0x01, 0x00)
  @Ebus.example("value 0", "50 22 5c 01 00", "00 00")
  model ErrorStatus is CrcRead<SIN>;

  /** state of the multifunction output MFA 1 */
  model OutputMFA1State is Wolf.OutputMFA1State;

  /** state of the variable output VA */
  model OutputVAState is Wolf.OutputVAState;

  /** heat demand of the heating circuit */
  @ext(0xb8, 0x02, 0x00)
  @Ebus.example("value 35.7", "50 22 b8 02 00", "65 01")
  model HeatDemandTemp is CrcRead<otemp10>;

  /** domestic hot water setpoint */
  @ext(0xe4, 0x03, 0x00)
  @Ebus.example("value 50.0", "50 22 e4 03 00", "f4 01")
  model DHWSetValue is CrcRead<otemp10>;

  /** outside sensor B1 */
  @ext(0x74, 0x0c, 0x00)
  @Ebus.example("value 15.0", "50 22 74 0c 00", "96 00")
  model OutsideTemp is CrcRead<otemp10>;

  /** de-couple sensor B22 (hydraulic separator or plate exchanger, secondary side) */
  @ext(0x28, 0x0d, 0x00)
  @Ebus.example("value 59.6", "50 22 28 0d 00", "54 02")
  model DeCoupleTemp is CrcRead<otemp10>;

  /** domestic hot water sensor B3 */
  @ext(0xcc, 0x0e, 0x00)
  @Ebus.example("value 36.1", "50 22 cc 0e 00", "69 01")
  model DHWTemp is CrcRead<otemp10>;

  /** configuration status */
  @ext(0xb0, 0x10, 0x00)
  @Ebus.example("value 76", "50 22 b0 10 00", "4c 00")
  model ConfigStatus is CrcRead<UIN>;

  /** outside temperature, weighted over time */
  @ext(0x7e, 0x0c, 0x0a)
  @Ebus.example("value 13.4", "50 22 7e 0c 0a", "86 00")
  model OutsideWeightedTemp is CrcRead<otemp10>;

  /** firmware version, major part */
  @ext(0x45, 0x99, 0x01)
  @Ebus.example("value 266", "50 22 45 99 01", "0a 01")
  model VersionMajor is CrcRead<SIN>;

  /** firmware version, minor part */
  @ext(0xa1, 0x9a, 0x01)
  @Ebus.example("value 18", "50 22 a1 9a 01", "12 00")
  model VersionMinor is CrcRead<SIN>;

  // Heating-circuit and hot-water settings, read side only (writes are a separate lot).

  /** normal room temperature setpoint */
  @ext(0x70, 0x05, 0x00)
  @Ebus.example("value 21.5", "50 22 70 05 00", "d7 00")
  model RoomNormalTemp is CrcRead<otemp10>;

  /** setback room temperature setpoint */
  @ext(0x58, 0x08, 0x00)
  @Ebus.example("value 16.0", "50 22 58 08 00", "a0 00")
  model RoomSetbackTemp is CrcRead<otemp10>;

  // Written: Priority and Parallel, the two values of the write test (evidence write-tests-2026-12-27). Sliding was
  // written to the room units only, never to the manager.
  /** priority of the hot water loading over the heating circuit */
  @wcrc(0x23, 0x00)
  @inherit(crcr, crcwi)
  @Ebus.example("value Priority", "50 22 d8 23 00", "00 00")
  model DHWLoadingPriority {
    @in(false)
    value: DHWOperation;

    @out(true)
    Value: DHWOperationWritten;
  }

  /** current burner modulation */
  @ext(0x48, 0x2c, 0x00)
  @Ebus.example("value 8", "50 22 48 2c 00", "08 00")
  model ModulationStatus is CrcRead<percent16>;

  // The boiler flow temperature above the hot-water setpoint while loading. The vendor form gives register 45 as 576. Range 10.0 to
  // 30.0, from the form and the manual (83258404 p. 98).
  /** hot water excess over its setpoint, as a temperature difference (parameter 576) */
  @wcrc(0x2d, 0x00)
  @inherit(crcr, crcwi)
  @Ebus.example("value 10.0", "50 22 14 2d 00", "64 00")
  model DHWExcessTemp {
    @in(false)
    value: excess10;

    @out(true)
    @minValue(10)
    @maxValue(30)
    @step(0.5)
    Value: excess10;
  }

  // Settings, read and written. The system manager acknowledges a write from any master but
  // takes the value only from source address 0xff (`write -s ff`).

  /** blocking time before a further boiler of the cascade is switched on */
  @wcrc(0x25, 0x00)
  @inherit(crcr, crcwi)
  @Ebus.example("value 1", "50 22 4c 25 00", "01 00")
  model BlockingTime {
    @minValue(0)
    @maxValue(30)
    value: minutes16;
  }

  // Evidence sequence-change-hidden-settings-2026-12-28.
  /** running time after which the boiler sequence of the cascade changes over; no value while SequenceChange is Sequence1 */
  @wcrc(0xec, 0xfd)
  @inherit(crcr, crcwi)
  @Ebus.example("value 50", "50 22 3d ec fd", "32 00")
  model ChangeOverTime {
    @minValue(0)
    @maxValue(250)
    value: hours16;
  }

  // Parameter 552. Range 8.0 to 78.0, factory 8.0, from the manual (83258404 p. 91). 8.0, 8.5,
  // 10.0 and 50.5 are taken from ff.
  /** minimum temperature at the de-couple sensor */
  @wcrc(0xe7, 0xfd)
  @inherit(crcr, crcwi)
  @Ebus.example("value 50.5", "50 22 81 e7 fd", "f9 01")
  model DeCoupleMinTemp {
    @minValue(8)
    @maxValue(78)
    @step(0.5)
    value: otemp10;
  }

  // Range 8.0 to 78.0 from the manual (83258404 p. 92). A write of 78.5 is acknowledged and not
  // taken; 77.5 is taken.
  /** de-couple maximum temperature (parameter 553) */
  @wcrc(0xe6, 0xfd)
  @inherit(crcr, crcwi)
  @Ebus.example("value 77.5", "50 22 dd e6 fd", "07 03")
  model DeCoupleMaxTemp {
    @minValue(8)
    @maxValue(78)
    @step(0.5)
    value: otemp10;
  }

  /** maximum flow temperature limit */
  @wcrc(0x28, 0x00)
  @inherit(crcr, crcwi)
  @Ebus.example("value 81.5", "50 22 64 28 00", "2f 03")
  model SupplyMaxTemp {
    @minValue(8)
    @maxValue(82)
    @step(0.5)
    value: otemp10;
  }

  /** configured hot water setpoint */
  @wcrc(0x13, 0x00)
  @inherit(crcr, crcwi)
  @Ebus.example("value 49.5", "50 22 54 13 00", "ef 01")
  model DHWSetpoint {
    @minValue(40)
    @maxValue(60)
    @step(0.5)
    value: otemp10;
  }

  /** day of the legionella protection */
  @wcrc(0x01, 0x01)
  @inherit(crcr, crcwi)
  @Ebus.example("value Tuesday", "50 22 5d 01 01", "02 00")
  model DHWLegionellaDay {
    value: legionellaDay;
  }

  /** circulation pump during the legionella protection */
  @wcrc(0xf3, 0x13)
  @inherit(crcr, crcwi)
  @Ebus.example("value on", "50 22 f3 f3 13", "01 00")
  model CircWithLegionella {
    value: onoff16;
  }

  // The vendor service tool takes 1.0 to 7.0 K: it refuses 8.0 with "1-7K" and sends nothing
  // (simulator write test, 2026-12-19). Until 3.9.0 the upper bound was 20.
  /** switching differential of the calorifier */
  @wcrc(0xe2, 0xfd)
  @inherit(crcr, crcwi)
  @Ebus.example("value 2.0", "50 22 f1 e2 fd", "14 00")
  model CalorifierSwitchDiff {
    @minValue(1)
    @maxValue(7)
    @step(0.5)
    value: diff10;
  }

  /** hot water switching differential, below the setpoint */
  @wcrc(0x40, 0x01)
  @inherit(crcr, crcwi)
  @Ebus.example("value -5.0", "50 23 bf 40 01 ce ff")
  model DHWSwitchDiff {
    @minValue(-10)
    @maxValue(-1)
    @step(0.5)
    value: diff10;
  }

  /** maximum hot water loading time */
  @wcrc(0x80, 0x01)
  @inherit(crcr, crcwi)
  @Ebus.example("value 0", "50 22 f1 80 01", "00 00")
  model DHWLoadTime {
    @minValue(0)
    @maxValue(180)
    @step(10)
    value: minutes16;
  }

  /** hot water setpoint of the legionella protection */
  @wcrc(0x87, 0x05)
  @inherit(crcr, crcwi)
  @Ebus.example("value 60.0", "50 22 3d 87 05", "58 02")
  model LegionellaSetpoint {
    @minValue(40)
    @maxValue(80)
    @step(0.5)
    value: otemp10;
  }

  /** running time of the circulation pump during legionella protection */
  @wcrc(0xb1, 0x09)
  @inherit(crcr, crcwi)
  @Ebus.example("value 600", "50 22 29 b1 09", "58 02")
  model LegionellaCirculationTime {
    @minValue(180)
    @maxValue(1200)
    @step(60)
    value: seconds16;
  }

  /** factor 1/P of the power controller of the cascade */
  @wcrc(0x9f, 0x02)
  @inherit(crcr, crcwi)
  @Ebus.example("value 100", "50 23 98 9f 02 64 00")
  model RegulationP {
    @minValue(10)
    @maxValue(300)
    value: SIN;
  }

  /** factor I of the power controller of the cascade */
  @wcrc(0x9e, 0x02)
  @inherit(crcr, crcwi)
  @Ebus.example("value 100", "50 22 8e 9e 02", "64 00")
  model RegulationI {
    @minValue(10)
    @maxValue(200)
    value: SIN;
  }

  // Limits of the optimal operating range of the cascade (vendor parameters 535 and 536), in
  // percent of burner load: the manual gives 30 % to the maximum for the lower limit and the
  // minimum to 100 % for the upper one, so each bound depends on the other register.

  /** upper limit of the optimal operating range of the cascade */
  @wcrc(0xea, 0xfd)
  @inherit(crcr, crcwi)
  @Ebus.example("value 79", "50 22 a9 ea fd", "4f 00")
  model ModulationMax {
    @minValue(30)
    @maxValue(100)
    value: percent16;
  }

  /** lower limit of the optimal operating range of the cascade */
  @wcrc(0xeb, 0xfd)
  @inherit(crcr, crcwi)
  @Ebus.example("value 31", "50 22 f5 eb fd", "1f 00")
  model ModulationMin {
    @minValue(30)
    @maxValue(100)
    value: percent16;
  }

  // Established by the register survey of 2026-11-19 and the vendor service tool's
  // screens (see evidence): settings of the cascade and of the hot water, and the primary
  // sensor of the plate exchanger.
  // Settings with a range below: the range is on the write line only, so that ebusd refuses a value outside it and the read
  // still shows whatever the device holds. Both fields are named "value" in the CSV.

  // Written: 5.0 to 20.0, from the vendor form and the manual (83258404 p. 88).
  /** modulation differential added to the system setpoint for the modulation limit (parameter 538) */
  @wcrc(0xe9, 0xfd)
  @inherit(crcr, crcwi)
  @Ebus.example("value 10.0", "50 22 4d e9 fd", "64 00")
  model ModulationDiffTemp {
    @in(false)
    value: diff10;

    @out(true)
    @minValue(5)
    @maxValue(20)
    @step(0.5)
    Value: diff10;
  }

  // Written: 1.0 to 10.0, from the vendor form and the manual (83258404 p. 91).
  /** de-couple excess over the system setpoint (parameter 551) */
  @wcrc(0xe8, 0xfd)
  @inherit(crcr, crcwi)
  @Ebus.example("value 6.0", "50 22 11 e8 fd", "3c 00")
  model DeCoupleExcessTemp {
    @in(false)
    value: diff10;

    @out(true)
    @minValue(1)
    @maxValue(10)
    @step(0.5)
    Value: diff10;
  }

  // The calorifier of the cascade is the buffer storage ("stock tampon", menu "Tampon" of the
  // manual, parameter 561, 0.0 to 10.0 K), not the hot-water cylinder.
  /** calorifier (buffer storage) excess, to make up for the losses of the pipes (parameter 561) */
  @wcrc(0xe3, 0xfd)
  @inherit(crcr, crcwi)
  @Ebus.example("value 1.0", "50 22 ad e3 fd", "0a 00")
  model CalorifierExcessTemp {
    @in(false)
    value: diff10;

    @out(true)
    @minValue(0)
    @maxValue(10)
    @step(0.5)
    Value: diff10;
  }

  // Written: 1 to 31. The vendor form also lists an empty first entry (0), which is read and not written.
  /** day of the start of summer time (parameter 593) */
  @wcrc(0xde, 0xfd)
  @inherit(crcr, crcwi)
  @Ebus.example("value 29", "50 22 09 de fd", "1d 00")
  model SummerTimeStartDay {
    @in(false)
    value: SIN;

    @out(true)
    @minValue(1)
    @maxValue(31)
    Value: SIN;
  }

  /** month of the start of summer time (parameter 593) */
  @wcrc(0xdf, 0xfd)
  @inherit(crcr, crcwi)
  @Ebus.example("value March", "50 22 55 df fd", "03 00")
  model SummerTimeStartMonth {
    value: month;
  }

  // Written: as the day of the start.
  /** day of the end of summer time (parameter 594) */
  @wcrc(0xe0, 0xfd)
  @inherit(crcr, crcwi)
  @Ebus.example("value 25", "50 22 49 e0 fd", "19 00")
  model SummerTimeEndDay {
    @in(false)
    value: SIN;

    @out(true)
    @minValue(1)
    @maxValue(31)
    Value: SIN;
  }

  /** month of the end of summer time (parameter 594) */
  @wcrc(0xe1, 0xfd)
  @inherit(crcr, crcwi)
  @Ebus.example("value October", "50 22 15 e1 fd", "0a 00")
  model SummerTimeEndMonth {
    value: month;
  }

  // Boiler sequences of the cascade (parameters 533, 534): each position holds the
  // boiler that comes first or second in that sequence. 0 is A, 1 is B; 240 is an empty position, which
  // the vendor tool shows as "--" and ebusd as the number. To swap two boilers the tool writes the first
  // position, then the second, one telegram each: in between both hold the same boiler (evidence
  // vendor-tool-simulated-settings-2026-12-27, simulated bus). Written: A and B, the two boilers of the write test
  // (evidence write-tests-5-2027-01-01), for a cascade of two boilers.

  /** boiler sequence 1, first position */
  @wcrc(0xca, 0xfd)
  @inherit(crcr, crcwi)
  @Ebus.example("value A", "50 22 95 ca fd", "00 00")
  model BoilerSequence1First {
    value: cascadeBoiler;
  }

  /** boiler sequence 1, second position */
  @wcrc(0xcb, 0xfd)
  @inherit(crcr, crcwi)
  @Ebus.example("value B", "50 22 c9 cb fd", "01 00")
  model BoilerSequence1Second {
    value: cascadeBoiler;
  }

  // Evidence sequence-change-hidden-settings-2026-12-28.
  /** boiler sequence 2, first position; no value while SequenceChange is Sequence1 */
  @wcrc(0xd4, 0xfd)
  @inherit(crcr, crcwi)
  model BoilerSequence2First {
    value: cascadeBoiler;
  }

  /** boiler sequence 2, second position */
  @wcrc(0xd5, 0xfd)
  @inherit(crcr, crcwi)
  model BoilerSequence2Second {
    value: cascadeBoiler;
  }

  // Places 3 to 5 of both sequences: the manager of an installation with two boilers answered C, D and E (2, 3 and 4).

  /** boiler sequence 1, third position; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model BoilerSequence1Third is Wolf.HcBoilerSequence1Third;

  /** boiler sequence 1, fourth position; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model BoilerSequence1Fourth is Wolf.HcBoilerSequence1Fourth;

  /** boiler sequence 2, third position; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model BoilerSequence2Third is Wolf.HcBoilerSequence2Third;

  /** boiler sequence 2, fourth position; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model BoilerSequence2Fourth is Wolf.HcBoilerSequence2Fourth;

  /** boiler sequence 1, fifth position; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model BoilerSequence1Fifth is Wolf.HcBoilerSequence1Fifth;

  /** boiler sequence 2, fifth position; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model BoilerSequence2Fifth is Wolf.HcBoilerSequence2Fifth;

  // Written: 8.0 to 80.0, at most the hot-water setpoint, as in the vendor form; the sidecar names DHWSetpoint. The
  // manual prints 8.0 to 50.0 (83258404 p. 95).
  /** reduced hot-water setpoint (parameter 573) */
  @wcrc(0x8a, 0x02)
  @inherit(crcr, crcwi)
  @Ebus.example("value 8.0", "50 22 12 8a 02", "50 00")
  model DHWSetbackTemp {
    @in(false)
    value: otemp10;

    @out(true)
    @minValue(8)
    @maxValue(80)
    @step(0.5)
    Value: otemp10;
  }

  // Quarter hours since midnight in the low byte (34 is 08:30), the high byte 0: a time of day.
  /** start time of the legionella protection (parameter 581) */
  @wcrc(0xf4, 0xfd)
  @inherit(crcr, crcwi)
  @Ebus.example("value 08:30", "50 22 d5 f4 fd", "22 00")
  model LegionellaStartTime {
    value: TTQ;
    @maxLength(1) ign: IGN;
  }

  /** primary sensor B24 of the plate exchanger; -100.0 when not fitted */
  @ext(0x72, 0x40, 0x0a)
  @Ebus.example("value 59.3", "50 22 72 40 0a", "51 02")
  model PlateExchangerPrimaryTemp is CrcRead<otemp10>;

  // From the vendor service tool's screens (evidence ebusd-test-session-2026-12-18):
  // the tool reads them with `09 02`, which the manager answers as `50 22`.

  // Written: 8.0 to 65.0, at least the hot-water setpoint, as in the vendor form; the sidecar names DHWSetpoint. The
  // manual prints 40.0 to 80.0 and warns of scalding above 60 (83258404 p. 96).
  /** maximum hot water setpoint (Engineer DHW, register 385) */
  @wcrc(0x81, 0x01)
  @inherit(crcr, crcwi)
  @Ebus.example("value 60.0", "50 22 ad 81 01", "58 02")
  model DHWMaxTemp {
    @in(false)
    value: otemp10;

    @out(true)
    @minValue(8)
    @maxValue(65)
    @step(0.5)
    Value: otemp10;
  }

  // Written: 10 to 100, from the vendor form and the manual (83258404 p. 100).
  /** maximum boiler load for hot water (Engineer DHW, register 5106) */
  @wcrc(0xf2, 0x13)
  @inherit(crcr, crcwi)
  model DHWMaxLoad {
    @in(false)
    value: loadPercent;

    @out(true)
    @minValue(10)
    @maxValue(100)
    @step(1)
    Value: loadPercent;
  }

  // The functions of the outputs and inputs and the sequence change: written with the lists of the vendor form, one other value
  // each on a real manager (evidence write-tests-3-2026-12-27). An effect on a pump or a boiler was not seen.

  // Written: without the neutralisation pump, which only the list of MFA 2 has.
  /** function of output MFA 1 (register 65011); must match what is connected to the output */
  @wcrc(0xf3, 0xfd)
  @inherit(crcr, crcwi)
  model OutputMFA1Function {
    @in(false)
    value: outputFunction;

    @out(true)
    Value: outputFunctionWritten;
  }

  /** function of output MFA 2 (register 64932); must match what is connected to the output */
  @wcrc(0xa4, 0xfd)
  @inherit(crcr, crcwi)
  model OutputMFA2Function {
    value: outputFunction;
  }

  // Written: as MFA 1.
  /** function of output VA (register 65009); must match what is connected to the output */
  @wcrc(0xf1, 0xfd)
  @inherit(crcr, crcwi)
  model OutputVAFunction {
    @in(false)
    value: outputFunction;

    @out(true)
    Value: outputFunctionWritten;
  }

  /** function of input H1 (register 65007); choices of the WCM-KA 2.0 and 3.0 (5 on the 3.0 only); on a first WCM-KA 2 is the system standby, 3 the special level */
  @wcrc(0xef, 0xfd)
  @inherit(crcr, crcwi)
  model InputH1Function {
    value: inputH1Function;
  }

  /** signal of the N1 analogue input (register 64962) */
  @wcrc(0xc2, 0xfd)
  @inherit(crcr, crcwi)
  model InputN1Signal {
    value: inputN1Signal;
  }

  /** sequence change of the cascade (register 65005) */
  @wcrc(0xed, 0xfd)
  @inherit(crcr, crcwi)
  model SequenceChange {
    value: sequenceChange;
  }

  // --- Weekly hot-water and circulation programs, read only, at the user level "service" ---
  // A second path to the programs the device at 50 holds (em1 DHWProgram… and CircProgram…, read
  // and written there): the system manager answers the same registers with the same bytes, 42 of
  // 42 slots (evidence modules-programs). Every line carries the ebusd user level "service", so
  // that only a client granted it sees these messages; the slots of em1 stay the public path, and
  // the only one written. Register: the weekday in the high nibble, the slot in the low nibble,
  // then the program (0x17 hot water, 0x1a circulation).

  /** hot-water program, Monday slot 1; em1 DHWProgramMon1 */
  @auth("service")
  @ext(0xa7, 0x10, 0x17)
  model DHWProgramMon1 is Wolf.SwitchTimes;

  /** hot-water program, Monday slot 2; em1 DHWProgramMon2 */
  @auth("service")
  @ext(0xfb, 0x11, 0x17)
  model DHWProgramMon2 is Wolf.SwitchTimes;

  /** hot-water program, Monday slot 3; em1 DHWProgramMon3 */
  @auth("service")
  @ext(0x1f, 0x12, 0x17)
  model DHWProgramMon3 is Wolf.SwitchTimes;

  /** hot-water program, Tuesday slot 1; em1 DHWProgramTue1 */
  @auth("service")
  @ext(0x2b, 0x20, 0x17)
  model DHWProgramTue1 is Wolf.SwitchTimes;

  /** hot-water program, Tuesday slot 2; em1 DHWProgramTue2 */
  @auth("service")
  @ext(0x77, 0x21, 0x17)
  model DHWProgramTue2 is Wolf.SwitchTimes;

  /** hot-water program, Tuesday slot 3; em1 DHWProgramTue3 */
  @auth("service")
  @ext(0x93, 0x22, 0x17)
  model DHWProgramTue3 is Wolf.SwitchTimes;

  /** hot-water program, Wednesday slot 1; em1 DHWProgramWed1 */
  @auth("service")
  @ext(0x9b, 0x30, 0x17)
  model DHWProgramWed1 is Wolf.SwitchTimes;

  /** hot-water program, Wednesday slot 2; em1 DHWProgramWed2 */
  @auth("service")
  @ext(0xc7, 0x31, 0x17)
  model DHWProgramWed2 is Wolf.SwitchTimes;

  /** hot-water program, Wednesday slot 3; em1 DHWProgramWed3 */
  @auth("service")
  @ext(0x23, 0x32, 0x17)
  model DHWProgramWed3 is Wolf.SwitchTimes;

  /** hot-water program, Thursday slot 1; em1 DHWProgramThu1 */
  @auth("service")
  @ext(0x6f, 0x40, 0x17)
  model DHWProgramThu1 is Wolf.SwitchTimes;

  /** hot-water program, Thursday slot 2; em1 DHWProgramThu2 */
  @auth("service")
  @ext(0x33, 0x41, 0x17)
  model DHWProgramThu2 is Wolf.SwitchTimes;

  /** hot-water program, Thursday slot 3; em1 DHWProgramThu3 */
  @auth("service")
  @ext(0xd7, 0x42, 0x17)
  model DHWProgramThu3 is Wolf.SwitchTimes;

  /** hot-water program, Friday slot 1; em1 DHWProgramFri1 */
  @auth("service")
  @ext(0xdf, 0x50, 0x17)
  model DHWProgramFri1 is Wolf.SwitchTimes;

  /** hot-water program, Friday slot 2; em1 DHWProgramFri2 */
  @auth("service")
  @ext(0x83, 0x51, 0x17)
  model DHWProgramFri2 is Wolf.SwitchTimes;

  /** hot-water program, Friday slot 3; em1 DHWProgramFri3 */
  @auth("service")
  @ext(0x67, 0x52, 0x17)
  model DHWProgramFri3 is Wolf.SwitchTimes;

  /** hot-water program, Saturday slot 1; em1 DHWProgramSat1 */
  @auth("service")
  @ext(0x53, 0x60, 0x17)
  model DHWProgramSat1 is Wolf.SwitchTimes;

  /** hot-water program, Saturday slot 2; em1 DHWProgramSat2 */
  @auth("service")
  @ext(0x0f, 0x61, 0x17)
  model DHWProgramSat2 is Wolf.SwitchTimes;

  /** hot-water program, Saturday slot 3; em1 DHWProgramSat3 */
  @auth("service")
  @ext(0xeb, 0x62, 0x17)
  model DHWProgramSat3 is Wolf.SwitchTimes;

  /** hot-water program, Sunday slot 1; em1 DHWProgramSun1 */
  @auth("service")
  @ext(0xe3, 0x70, 0x17)
  model DHWProgramSun1 is Wolf.SwitchTimes;

  /** hot-water program, Sunday slot 2; em1 DHWProgramSun2 */
  @auth("service")
  @ext(0xbf, 0x71, 0x17)
  model DHWProgramSun2 is Wolf.SwitchTimes;

  /** hot-water program, Sunday slot 3; em1 DHWProgramSun3 */
  @auth("service")
  @ext(0x5b, 0x72, 0x17)
  model DHWProgramSun3 is Wolf.SwitchTimes;

  /** circulation program, Monday slot 1; em1 CircProgramMon1 */
  @auth("service")
  @ext(0xaa, 0x10, 0x1a)
  model CircProgramMon1 is Wolf.SwitchTimes;

  /** circulation program, Monday slot 2; em1 CircProgramMon2 */
  @auth("service")
  @ext(0xf6, 0x11, 0x1a)
  model CircProgramMon2 is Wolf.SwitchTimes;

  /** circulation program, Monday slot 3; em1 CircProgramMon3 */
  @auth("service")
  @ext(0x12, 0x12, 0x1a)
  model CircProgramMon3 is Wolf.SwitchTimes;

  /** circulation program, Tuesday slot 1; em1 CircProgramTue1 */
  @auth("service")
  @ext(0x26, 0x20, 0x1a)
  model CircProgramTue1 is Wolf.SwitchTimes;

  /** circulation program, Tuesday slot 2; em1 CircProgramTue2 */
  @auth("service")
  @ext(0x7a, 0x21, 0x1a)
  model CircProgramTue2 is Wolf.SwitchTimes;

  /** circulation program, Tuesday slot 3; em1 CircProgramTue3 */
  @auth("service")
  @ext(0x9e, 0x22, 0x1a)
  model CircProgramTue3 is Wolf.SwitchTimes;

  /** circulation program, Wednesday slot 1; em1 CircProgramWed1 */
  @auth("service")
  @ext(0x96, 0x30, 0x1a)
  model CircProgramWed1 is Wolf.SwitchTimes;

  /** circulation program, Wednesday slot 2; em1 CircProgramWed2 */
  @auth("service")
  @ext(0xca, 0x31, 0x1a)
  model CircProgramWed2 is Wolf.SwitchTimes;

  /** circulation program, Wednesday slot 3; em1 CircProgramWed3 */
  @auth("service")
  @ext(0x2e, 0x32, 0x1a)
  model CircProgramWed3 is Wolf.SwitchTimes;

  /** circulation program, Thursday slot 1; em1 CircProgramThu1 */
  @auth("service")
  @ext(0x62, 0x40, 0x1a)
  model CircProgramThu1 is Wolf.SwitchTimes;

  /** circulation program, Thursday slot 2; em1 CircProgramThu2 */
  @auth("service")
  @ext(0x3e, 0x41, 0x1a)
  model CircProgramThu2 is Wolf.SwitchTimes;

  /** circulation program, Thursday slot 3; em1 CircProgramThu3 */
  @auth("service")
  @ext(0xda, 0x42, 0x1a)
  model CircProgramThu3 is Wolf.SwitchTimes;

  /** circulation program, Friday slot 1; em1 CircProgramFri1 */
  @auth("service")
  @ext(0xd2, 0x50, 0x1a)
  model CircProgramFri1 is Wolf.SwitchTimes;

  /** circulation program, Friday slot 2; em1 CircProgramFri2 */
  @auth("service")
  @ext(0x8e, 0x51, 0x1a)
  model CircProgramFri2 is Wolf.SwitchTimes;

  /** circulation program, Friday slot 3; em1 CircProgramFri3 */
  @auth("service")
  @ext(0x6a, 0x52, 0x1a)
  model CircProgramFri3 is Wolf.SwitchTimes;

  /** circulation program, Saturday slot 1; em1 CircProgramSat1 */
  @auth("service")
  @ext(0x5e, 0x60, 0x1a)
  model CircProgramSat1 is Wolf.SwitchTimes;

  /** circulation program, Saturday slot 2; em1 CircProgramSat2 */
  @auth("service")
  @ext(0x02, 0x61, 0x1a)
  model CircProgramSat2 is Wolf.SwitchTimes;

  /** circulation program, Saturday slot 3; em1 CircProgramSat3 */
  @auth("service")
  @ext(0xe6, 0x62, 0x1a)
  model CircProgramSat3 is Wolf.SwitchTimes;

  /** circulation program, Sunday slot 1; em1 CircProgramSun1 */
  @auth("service")
  @ext(0xee, 0x70, 0x1a)
  model CircProgramSun1 is Wolf.SwitchTimes;

  /** circulation program, Sunday slot 2; em1 CircProgramSun2 */
  @auth("service")
  @ext(0xb2, 0x71, 0x1a)
  model CircProgramSun2 is Wolf.SwitchTimes;

  /** circulation program, Sunday slot 3; em1 CircProgramSun3 */
  @auth("service")
  @ext(0x56, 0x72, 0x1a)
  model CircProgramSun3 is Wolf.SwitchTimes;
}
