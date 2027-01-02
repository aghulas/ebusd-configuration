import "@ebusd/ebus-typespec";
import "../_templates.tsp";
import "./_templates.tsp";

using Ebus;
using Ebus.Num;
using Ebus.Str;
using Ebus.Dtm;

namespace Wolf;

// --- shared register-read template (precomputed address CRC, see 15.w.ka.tsp / evidence) ---

/** register read whose first ID byte is the precomputed Weishaupt CRC-8 (poly 0x5C) */
@base(MF, 0x22)
model crcr {}

/** register read with a precomputed address checksum */
@inherit(crcr)
model CrcRead<T> {
  value: T;
}

/**
 * register write: ebusd computes the first ID byte when sending, a CRC-8 (poly 0x5C) over the
 * register address and the value
 */
@write
@base(MF, 0x23)
model crcw {}

/**
 * register write as crcw, for user level "install": a setting the device shows only on its
 * installer level (menu key held 3 s on the room unit, module and system manager)
 */
@write
@auth("install")
@base(MF, 0x23)
model crcwi {}

/**
 * Setting read with 50 22 and written with 50 23, one register per telegram, both with the
 * checksum computed at run time (`@wcrc` on the model).
 */
@inherit(crcr, crcw)
model CrcSetting<T> {
  value: T;
}

// --- heating-circuit registers of the room units (FS), read side, see evidence ---
// A room unit and its heating module answer the same register numbers, each with its own value.

/** flow temperature the heating circuit requests from the heat source */
@ext(0xb8, 0x02, 0x00)
model HeatDemandTemp is CrcRead<otemp10>;

/** flow setpoint of the heating circuit */
@ext(0x2c, 0x04, 0x00)
model SupplyHCSetTemp is CrcRead<otemp10>;

/** outside temperature */
@ext(0x74, 0x0c, 0x00)
model OutsideTemp is CrcRead<otemp10>;

/** outside temperature, weighted over time */
@ext(0x7e, 0x0c, 0x0a)
model OutsideWeightedTemp is CrcRead<otemp10>;

/** room temperature */
@ext(0xec, 0x11, 0x00)
model RoomTemp is CrcRead<otemp10>;

/** floor-drying temperature, 0x8000 when no floor-drying sensor is connected */
@ext(0x5e, 0x13, 0x0a)
model FloorDryingTemp is CrcRead<otemp10>;

/** room-thermostat temperature, 0x8000 when no room thermostat is connected */
@ext(0x92, 0x1d, 0x0a)
model RoomThermostatTemp is CrcRead<otemp10>;

// Second group of survey reads (see evidence): software version, hot-water settings and fault
// log of the room units, mixer parameter and version of the heating modules. Read only.

/** software version, major part (327 for the room unit 327.26, 372 for the module 372.03) */
@ext(0x45, 0x99, 0x01)
model UnitVersionMajor is CrcRead<SIN>;

/** software version, minor part */
@ext(0xa1, 0x9a, 0x01)
model UnitVersionMinor is CrcRead<SIN>;

// Hot-water settings as the room unit stores them (parameters 133, 343 / 423, 601, 605, 609).
// Where the system manager prepares the hot water, the values in use are the manager's.

/** hot water loading with priority over the heating circuit, sliding or in parallel */
@ext(0xd8, 0x23, 0x00)
model UnitDHWLoadingPriority is CrcRead<DHWOperation>;

/** reduced hot-water setpoint (parameter 133) */
@ext(0x12, 0x8a, 0x02)
model UnitDHWSetbackTemp is CrcRead<otemp10>;

/** maximum hot-water temperature (parameter 601) */
@ext(0xad, 0x81, 0x01)
model UnitDHWMaxTemp is CrcRead<otemp10>;

/** day of the legionella protection (parameter 605) */
@ext(0x5d, 0x01, 0x01)
model UnitDHWLegionellaDay is CrcRead<legionellaDay>;

// P609, shown by two values on a WCM-FS 96.22: 3:00 min read 180, 5:00 min read 300. It also times
// the circulation request of a hot-water push started on the unit (evidence ww-push-room-unit).
/** running time of the circulation pump during the legionella protection and at the start of a hot-water push (parameter 609) */
@ext(0x29, 0xb1, 0x09)
model UnitLegionellaCirculationTime is CrcRead<seconds16>;

// Fault log of the room unit, the same registers as on the system manager's circuit: the
// selector picks the entry (0 = most recent); the vendor tool's History tab writes it 0 to 9
// as soon as the tab is shown, and again on Read, and leaves it at 9 (simulator write test W5,
// 2026-12-19). It is not a fault: named ErrorId until 3.9.0.

/** selected fault-log entry (0 = most recent) */
@ext(0xab, 0x9a, 0x0b)
model UnitHistorySelector is CrcRead<SIN>;

/** fault code of the selected entry */
@ext(0xf7, 0x9b, 0x0b)
model UnitErrorCode is CrcRead<SIN>;

/** fault type of the selected entry */
@ext(0x3f, 0x9c, 0x0b)
model UnitErrorType is CrcRead<SIN>;

/** device that raised the selected entry */
@ext(0x63, 0x9d, 0x0b)
model UnitErrorDevice is CrcRead<SIN>;

/** fault minute */
@ext(0xdb, 0x9f, 0x0b)
model UnitErrorMinute is CrcRead<SIN>;

/** fault hour */
@ext(0xc7, 0xa0, 0x0b)
model UnitErrorHour is CrcRead<SIN>;

/** fault day of the month */
@ext(0x9b, 0xa1, 0x0b)
model UnitErrorDay is CrcRead<SIN>;

/** fault month */
@ext(0x7f, 0xa2, 0x0b)
model UnitErrorMonth is CrcRead<month>;

/** fault year */
@ext(0x23, 0xa3, 0x0b)
model UnitErrorYear is CrcRead<SIN>;

// Third group of survey reads (approved by the owner on 2026-11-19, see evidence).

/**
 * Event counters of the boiler automat, one memory read of EEPROM 0x01d8 to 0x01e5, the
 * values the vendor tool's developer window shows with the firmware symbols EEA_HBRONTAG,
 * EEA_NZUENDTAG, EEA_N_PON, EEA_N_KON, EEA_RES_CNT, EEA_SHUT_OFF.
 */
@inherit(memr)
@ext(0xd4, 0x06, 0x01, 0xd2, 0xd8)
model EventCounters {
  // EEA_HBRONTAG and EEA_NZUENDTAG ("today"): the names rest on the symbols only; both read 0
  // on both boilers, no change has been seen.
  /** burner hours of the current day, by the firmware symbol */
  @unit("h")
  BurnerHoursToday: UCH;

  /** ignitions of the current day, by the firmware symbol */
  IgnitionsToday: UCH;

  /** number of mains switch-ons */
  PowerOnCount: U3N;

  // EEA_N_KON, three bytes at EEPROM 0x01dd: 4 and 3 on the two boilers; what it counts is not
  // established.
  /** sixth to eighth byte, meaning not established */
  Ukn6: U3N;

  /** number of resets */
  ResetCount: U3N;

  /** number of shut-offs */
  ShutOffCount: U3N;
}

/** day of the start of summer time (parameter 153) */
@ext(0x09, 0xde, 0xfd)
model UnitSummerTimeStartDay is CrcRead<SIN>;

/** month of the start of summer time (parameter 153) */
@ext(0x55, 0xdf, 0xfd)
model UnitSummerTimeStartMonth is CrcRead<month>;

/** day of the end of summer time (parameter 154) */
@ext(0x49, 0xe0, 0xfd)
model UnitSummerTimeEndDay is CrcRead<SIN>;

/** month of the end of summer time (parameter 154) */
@ext(0x15, 0xe1, 0xfd)
model UnitSummerTimeEndMonth is CrcRead<month>;

// Clock of the room unit, read only: registers 290 to 294 hold a running date and time (the
// minute followed the clock of the reading host over two passes on three units). Same registers
// and check bytes as the clock of the system manager (50.w.em1). The year is on two digits (26
// for 2026). Register 289 is the day of the week, Monday = 1 (read 4, 2 and 3 on a Thursday, a
// Tuesday and a Wednesday on the room unit of circuits 1 and 2); the value list is that of the
// system manager, whose own register read 7 on a Sunday (evidence hot-water-start-2026-12-27); not
// yet seen on a room unit. The neighbouring registers 288, 295 and 296 are not established on the
// room unit and are left out.

/** clock of the room unit, day of the week */
@ext(0x61, 0x21, 0x01)
model UnitSystemWeekday is CrcRead<weekday>;

/** clock of the room unit, day of the month */
@ext(0x85, 0x22, 0x01)
model UnitSystemDay is CrcRead<SIN>;

/** clock of the room unit, month */
@ext(0xd9, 0x23, 0x01)
model UnitSystemMonth is CrcRead<month>;

/** clock of the room unit, year on two digits */
@ext(0x11, 0x24, 0x01)
model UnitSystemYear is CrcRead<SIN>;

/** clock of the room unit, hour */
@ext(0x4d, 0x25, 0x01)
model UnitSystemHour is CrcRead<SIN>;

/** clock of the room unit, minute */
@ext(0xa9, 0x26, 0x01)
model UnitSystemMinute is CrcRead<SIN>;

/** hot water setpoint of the legionella protection, as the room unit stores it (parameter 606) */
@ext(0x3d, 0x87, 0x05)
model UnitLegionellaSetpoint is CrcRead<otemp10>;

/** state of the mixer-circuit pump of the heating module */
@ext(0x70, 0x52, 0x00)
model MixerPump is CrcRead<onoff16>;

// Read beside HcMode of the same module during a heating run: equal to its valveopening and
// valveclosing at rest, while opening and while closing, on both modules.
/** mixer motor of the heating module opening */
@ext(0x5c, 0x56, 0x00)
model MixerOpening is CrcRead<onoff16>;

/** mixer motor of the heating module closing */
@ext(0x00, 0x57, 0x00)
model MixerClosing is CrcRead<onoff16>;

// Only 0 was read, with --- on the panel (off); the unit is that of the vendor's register list.
/** burner short-cycle lock of the boiler automat (P34) */
@ext(0x9d, 0x43, 0x01)
model ShortCycleLock is CrcRead<minutes>;

// Read 1 while the contact on the input was closed and 0 while it was open. With the function
// of H1 set to standby (parameter 401), the closed contact put the circuits of the room unit
// in standby at the frost protection setpoint.
/** state of the H1 digital input of the heating module: on while its contact is closed */
@ext(0x32, 0x29, 0x0a)
model H1Status is CrcRead<onoff16>;

/** return temperature of the hot-water circulation below which its pump runs (parameter 610) */
@ext(0xcc, 0xa9, 0x04)
model CirculationReturnSetTemp is CrcRead<otemp10>;

/** mixer parameter of the heating module (parameter 365 / 425) */
@ext(0x61, 0x8f, 0x01)
model MixerParameter is CrcRead<diff10>;

// Room-unit reads established by the register survey and the vendor service tool (see evidence).

// Read 14.0 on a unit in setback (its setback setpoint) and 8.0 on another at the same time.
/** room setpoint in effect */
@ext(0x08, 0x12, 0x00)
model RoomSetpointTemp is CrcRead<otemp10>;

/** outside temperature mixed with the room unit's own weighting; -100.0 when not available */
@ext(0x5a, 0x1a, 0x0a)
model OutsideMixedTemp is CrcRead<otemp10>;

// Parameter 313 / 314 of the room unit; values 2, 3 and 5 read, the others in the order of the
// manual's list. The type limits the range of the maximum flow temperature: 50 at most for the two floor
// types (83277504 p. 48). On a simulated bus the vendor tool lowered that setting (register 40) to 50.0 when a
// floor type was chosen, wrote the type and then the temperature, and did not raise it on the way back (evidence
// vendor-tool-simulated-settings-2026-12-27).
// Three real circuits got the type alone, 5 and then their own 2 or 3 again: afterwards the slope (register 270)
// read the factory value of the restored type, and on one circuit register 40 had gone from 75.0 to 65.0 (evidence
// write-tests-3-2026-12-27). Which of the two writes did it was not read; a floor type was not tried on a unit.
/** heating circuit type */
@ext(0x19, 0x73, 0x09)
model HeatingCircuitType is CrcRead<circuitType>;

// Parameters 501 and 504 of the room unit (installer menu, regulation behaviour), registers 306
// and 296. Which register holds which parameter is in the vendor service tool's code: its
// room-unit forms (FS 2.0, earlier FS, remote control FB) bind register 306 to the combo box of
// parameter 501 (381 on the earlier FS, 350 on the FB) and register 296 to that of parameter
// 504 (385, 371), with the value lists below in that order. A third-party bridge gives register
// 306 as parameter 501 with the same list. Both read 1 on two room units; the service tool showed
// 1 of 306 as setback. Read only.

/** behaviour of the heating circuit in its reduced periods: frost protection only, or the setback room temperature */
@ext(0x35, 0x32, 0x01)
model ReducedOperation is CrcRead<reducedOperation>;

/** building construction of the heated rooms, heavy or light */
@ext(0x65, 0x28, 0x01)
model BuildingConstruction is CrcRead<buildingConstruction>;

// Register 274 of the vendor service tool ("type of operation"), read 11 on the three room units
// and 12 on the two modules. The value list is the one the vendor's eBUS / Modbus gateway gives
// for the operating mode of a room unit or a heating module (83272304 p. 46), plus value 20 named
// from the vendor service tool (see the list); its tie to this register rests on the value 11,
// shown on the bus to select heating program 1 (see evidence).
// A module reports the mode it would apply without a room unit; with one fitted, it follows
// the room unit. The value is the mode selected on the unit, not the state the circuit is in: 11
// was read in setback and in standby by the H1 input alike (four reads on three devices, the
// vendor service tool numbering the register 111, "Type of operation").
/** operating mode */
@ext(0x09, 0x12, 0x01)
model OperatingMode is CrcRead<operatingMode>;

/** normal room temperature setpoint */
@ext(0x70, 0x05, 0x00)
model RoomNormalTemp is CrcRead<otemp10>;

/** setback room temperature setpoint */
@ext(0x58, 0x08, 0x00)
model RoomSetbackTemp is CrcRead<otemp10>;

/** room temperature setpoint of the frost protection */
@ext(0x96, 0x14, 0x0a)
model RoomFrostProtectionTemp is CrcRead<otemp10>;

/** steepness of the heating curve */
@inherit(crcr)
@ext(0xcd, 0x0e, 0x01)
model GradientCurve {
  @divisor(10)
  value: SIN;
}

/** outside temperature of the summer / winter changeover; -40.0 = off */
@ext(0x25, 0x16, 0x01)
model SummerWinterChangeOverTemp is CrcRead<otemp10>;

/** maximum flow temperature */
@ext(0x64, 0x28, 0x00)
model SupplyMaxTemp is CrcRead<otemp10>;

/** minimum flow temperature */
@ext(0x81, 0x2b, 0x01)
model SupplyMinTemp is CrcRead<otemp10>;

/** lead time of the optimised switch-on */
@ext(0xb1, 0x10, 0x01)
model SwitchOnRuntime is CrcRead<minutes>;

/** start optimisation the room unit currently applies (register 315) */
@ext(0x31, 0x3b, 0x01)
model CurrentStartOptimisation is CrcRead<minutes>;

enum _roomUnitInputH1Function {
  StandbyFrostProtection: 0,
  SetbackLevel: 1,
  NormalLevel: 2,
}

/** function of input H1 of a room unit */
@values(_roomUnitInputH1Function)
scalar roomUnitInputH1Function extends SIN;

enum _screedDrying {
  DryingOff: 0,
  FunctionalHeating: 1,
  CuringHeating: 2,
  FunctionalThenCuringHeating: 3,
}

/** screed drying function of a heating circuit */
@values(_screedDrying)
scalar screedDrying extends SIN;

enum _pumpSpeedVariant {
  ByOperatingLevel: 0,
  ByCurve: 1,
}

/** how the speed of a heating-circuit pump is set */
@values(_pumpSpeedVariant)
scalar pumpSpeedVariant extends SIN;

/** function of input H1 (register 2651) */
@ext(0x7e, 0x5b, 0x0a)
model RoomUnitInputH1Function is CrcRead<roomUnitInputH1Function>;

enum _moduleInputH1Function {
  StandbyFrostProtection: 0,
  HeatSourceLock: 1,
  CirculationRequest: 2,
}

/** function of input H1 of a heating module */
@values(_moduleInputH1Function)
scalar moduleInputH1Function extends SIN;

/** hot-water switching differential of a room unit or module (P602, register 320), below the setpoint */
@ext(0x79, 0x40, 0x01)
model UnitDHWSwitchDiff is CrcRead<diff10>;

/** maximum hot-water charging time of a module (P604, register 384), 0 = off */
@ext(0xf1, 0x80, 0x01)
model ModuleMaxDHWChargingTime is CrcRead<minutes16>;

/** delay WTC (register 1556) */
@ext(0x9a, 0x14, 0x06)
model WTCDelay is CrcRead<seconds16>;

/** screed drying function (register 282) */
@ext(0x51, 0x1a, 0x01)
model ScreedDryingFunction is CrcRead<screedDrying>;

// Minutes: raw 20 is 20 min on the display (161). The vendor form divides by 5 to index a list.
/** switch-on advance (register 2418) */
@ext(0x45, 0x72, 0x09)
model SwitchOnAdvance is CrcRead<minutes16>;

/** frost protection temperature of a module (P466 / P426, register 2560) */
@ext(0x0a, 0x00, 0x0a)
model FrostProtectionTemp is CrcRead<otemp10>;

/** maximum pump speed of a module (register 303) */
@ext(0xad, 0x2f, 0x01)
model PumpSpeedMax is CrcRead<percent16>;

/** minimum pump speed of a module (register 304) */
@ext(0x8d, 0x30, 0x01)
model PumpSpeedMin is CrcRead<percent16>;

/** screed drying day of a module (register 2578) */
@ext(0x02, 0x12, 0x0a)
model ScreedDryingDay is CrcRead<SIN>;

// Tenths of a kelvin: 1.0, 2.0 and 3.0 K; 0 is "day off", -1.0 (f6 ff) is "off".
/** room thermostat function of a heating circuit (register 2588) */
@ext(0xce, 0x1c, 0x0a)
model RoomThermostatFunction is CrcRead<diff10>;

/** reduction of the room setpoint while there is a solar yield (register 129) */
@ext(0xac, 0x81, 0x00)
model SolarSetpointReduction is CrcRead<excess10>;

/** proportional room influence (register 271) */
@ext(0x91, 0x0f, 0x01)
model RoomInfluenceP is CrcRead<SIN>;

// The module acknowledged a write of this register alone and kept its value (evidence write-tests-2026-12-27).
// The vendor tool writes it to the room unit first, then to the module (evidence
// vendor-tool-simulated-settings-2026-12-27, a simulated remote control with a module).
/** adaptation of the heating curve (register 277) */
@ext(0xc1, 0x15, 0x01)
model Adaptation is CrcRead<onoff16>;

/** correction of the outside sensor (register 3103) */
@ext(0x2c, 0x1f, 0x0c)
model OutsideSensorCorrection is CrcRead<diff10>;

/** how the speed of the heating-circuit pump is set (register 3105) */
@ext(0x6c, 0x21, 0x0c)
model PumpSpeedVariant is CrcRead<pumpSpeedVariant>;

/** flow temperature differential of the boiler automat (P32, register 34) */
@ext(0x84, 0x22, 0x00)
model FlowDifferential is CrcRead<diff10>;

// P10. Bit 5 was set on the boiler whose display shows HA and clear on the one that shows H; the
// other bits were the same on both and are not named. A stored configuration: a sensor added or
// removed later shows only once the boiler is configured again.
/** outside sensor in the stored configuration of the boiler (P10), off or on */
@ext(0x8e, 0xd2, 0x0e)
@inherit(crcr)
model OutsideSensorConfigured {
  @values(_onoff)
  value: BI5;

  @maxLength(1)
  ign: IGN;
}

/** state of the multifunction output MFA 1 (register 65010) */
@ext(0x41, 0xf2, 0xfd)
model OutputMFA1State is CrcRead<onoff16>;

/** state of the variable output VA (register 65008) */
@ext(0xf9, 0xf0, 0xfd)
model OutputVAState is CrcRead<onoff16>;

/** fault code of the room unit, 0 when no fault is pending (register 1) */
@ext(0x5c, 0x01, 0x00)
model RoomUnitErrorStatus is CrcRead<SIN>;

/** outside temperature below which the frost protection starts */
@ext(0xb2, 0xbe, 0x02)
model FrostProtectionLimitTemp is CrcRead<otemp10>;

// --- registers of the heating modules (EM), read side, see evidence ---

/** flow temperature of the heating circuit */
@ext(0x90, 0x0f, 0x00)
model SupplyHCTemp is CrcRead<otemp10>;

/** boiler boost offset: added to the flow setpoint for the demand to the heat source */
@ext(0xed, 0x11, 0x01)
model BoilerMCBoostTemp is CrcRead<diff10>;

// --- information-value registers of the boiler automat (PBSB 50 22), read side, see evidence ---
// The WTC display shows these as "i" codes (menu Info). They share the generic register space
// with the system manager and the room units: the outside temperature (i33) is the shared read
// `OutsideTemp` of the room-unit section above. The sensor wired to a register differs by
// device. Shared by both boilers; the "i" code is cited on the per-boiler read.

/** flow temperature */
@ext(0x28, 0x0d, 0x00)
model SupplyTemp is CrcRead<otemp10>;

/** return temperature */
@ext(0x24, 0x16, 0x00)
model ReturnTemp is CrcRead<otemp10>;

/** flue gas temperature */
@ext(0x09, 0x45, 0x01)
model FlueGasTemp is CrcRead<otemp10>;

/** domestic hot water temperature */
@ext(0xcc, 0x0e, 0x00)
model DHWTemp is CrcRead<otemp10>;

/** hydraulic separator temperature */
@ext(0x66, 0x86, 0x02)
model HydraulicSeparatorTemp is CrcRead<otemp10>;

// Software versions: two bytes carrying the version the bus scan reports as "SW" (for the
// boiler automat, 0x11 0x04 = SW 1104). Kept as the raw bytes, like the scan.

/** WCM-CPU software version */
@inherit(crcr)
@ext(0x45, 0x99, 0x01)
model SoftwareVersionCPU {
  @maxLength(2)
  value: HEX;
}

/** WCM-CUI software version */
@inherit(crcr)
@ext(0xa1, 0x9a, 0x01)
model SoftwareVersionCUI {
  @maxLength(2)
  value: HEX;
}

// --- memory read of the boiler automat (PBSB 50 00), see evidence ---

/**
 * Memory read. The ID is the precomputed CRC-8 followed by items "code, address": the high
 * nibble of the code is the number of bytes minus one, the low nibble the memory area
 * (1 = RAM, 2 = EEPROM, 3 = XRAM); code 0x06 sets the high byte of the address. The answer
 * starts with a status byte, followed by the bytes of all items in order.
 */
@base(MF, 0x00)
model memr {
  /** first answer byte: 0, or the number of bytes asked for when the data read 0 */
  FirstByte: UCH;
}

/** Memory read as memr, for a message that declares FirstByte itself, so that a condition can test it. */
@base(MF, 0x00)
model memrBare {}

/**
 * First byte of a memory answer, 0 only: ebusd refuses a whole message for one value out of range, and
 * keeps the refused answer in its cache. Except 0xff: that is "no value" of the type, tested before the range,
 * and the values behind it are passed on. For a read whose wrong answer (first byte not 0) was seen to hold
 * plausible values.
 */
@minValue(0)
@maxValue(0)
scalar firstByteZero extends UCH;

/**
 * Hot-water switching difference P51 of a WTC-A automat in K (08.w.ga306, 08.w.ga12), as the panel shows it.
 * The vendor tool's table 0003362 stores minus three minus the panel value in three bits: raw 2
 * is -5 K, raw 3 is -6 K, both read beside the panel.
 */
enum _dhwSwitchDiffGa {
  `-3`: 0,
  `-4`: 1,
  `-5`: 2,
  `-6`: 3,
  `-7`: 4,
  `-8`: 5,
  `-9`: 6,
  `-10`: 7,
}

/**
 * Gas type of a WTC-A automat (parameter P11): bits 4 and 5 of EEPROM 0x19 hold the index of the
 * vendor tool's list plus one.
 */
enum _gasType {
  liquefiedGas: 1,
  naturalGas: 2,
  naturalGasFlueDamper: 3,
}

/** Hot-water setback P53 of a WTC-A automat in K: the byte is the size of a negative value. */
enum _storageSetbackGa {
  `-5`: 5,
  `-6`: 6,
  `-7`: 7,
  `-8`: 8,
  `-9`: 9,
  `-10`: 10,
  `-11`: 11,
  `-12`: 12,
  `-13`: 13,
  `-14`: 14,
  `-15`: 15,
  `-16`: 16,
  `-17`: 17,
  `-18`: 18,
  `-19`: 19,
  `-20`: 20,
}

/**
 * Service interval P70 of a WTC-A automat in h: hundreds of hours, 1000 to 5000. The raw value 9,
 * below the range, is the setting without an interval: the panel of a 25-A (03.15) shows "---".
 */
enum _serviceIntervalGa {
  off: 9,
  `1000`: 10,
  `1100`: 11,
  `1200`: 12,
  `1300`: 13,
  `1400`: 14,
  `1500`: 15,
  `1600`: 16,
  `1700`: 17,
  `1800`: 18,
  `1900`: 19,
  `2000`: 20,
  `2100`: 21,
  `2200`: 22,
  `2300`: 23,
  `2400`: 24,
  `2500`: 25,
  `2600`: 26,
  `2700`: 27,
  `2800`: 28,
  `2900`: 29,
  `3000`: 30,
  `3100`: 31,
  `3200`: 32,
  `3300`: 33,
  `3400`: 34,
  `3500`: 35,
  `3600`: 36,
  `3700`: 37,
  `3800`: 38,
  `3900`: 39,
  `4000`: 40,
  `4100`: 41,
  `4200`: 42,
  `4300`: 43,
  `4400`: 44,
  `4500`: 45,
  `4600`: 46,
  `4700`: 47,
  `4800`: 48,
  `4900`: 49,
  `5000`: 50,
}

/** Frost protection temperature P23 of a WTC-A automat in °C: five bits, signed, no offset. */
enum _frostProtectionGa {
  `-16`: 16,
  `-15`: 17,
  `-14`: 18,
  `-13`: 19,
  `-12`: 20,
  `-11`: 21,
  `-10`: 22,
  `-9`: 23,
  `-8`: 24,
  `-7`: 25,
  `-6`: 26,
  `-5`: 27,
  `-4`: 28,
  `-3`: 29,
  `-2`: 30,
  `-1`: 31,
  `0`: 0,
  `1`: 1,
  `2`: 2,
  `3`: 3,
  `4`: 4,
  `5`: 5,
  `6`: 6,
  `7`: 7,
  `8`: 8,
  `9`: 9,
  `10`: 10,
  `11`: 11,
  `12`: 12,
  `13`: 13,
  `14`: 14,
  `15`: 15,
}

/** Maximum spread A13 of a WTC-A automat in K: the raw value plus 12. */
enum _sensorSpreadGa {
  `12`: 0,
  `13`: 1,
  `14`: 2,
  `15`: 3,
  `16`: 4,
  `17`: 5,
  `18`: 6,
  `19`: 7,
  `20`: 8,
  `21`: 9,
  `22`: 10,
  `23`: 11,
  `24`: 12,
  `25`: 13,
  `26`: 14,
  `27`: 15,
  `28`: 16,
  `29`: 17,
  `30`: 18,
  `31`: 19,
  `32`: 20,
  `33`: 21,
  `34`: 22,
  `35`: 23,
  `36`: 24,
  `37`: 25,
  `38`: 26,
  `39`: 27,
  `40`: 28,
  `41`: 29,
  `42`: 30,
  `43`: 31,
}

/** Maximum rise of the flow temperature A9 of a WTC-A automat in K/s: the signed byte / -16. */
enum _supplyGradientGa {
  `0`: 0,
  `0.0625`: 255,
  `0.125`: 254,
  `0.1875`: 253,
  `0.25`: 252,
  `0.3125`: 251,
  `0.375`: 250,
  `0.4375`: 249,
  `0.5`: 248,
  `0.5625`: 247,
  `0.625`: 246,
  `0.6875`: 245,
  `0.75`: 244,
  `0.8125`: 243,
  `0.875`: 242,
  `0.9375`: 241,
  `1`: 240,
  `1.0625`: 239,
  `1.125`: 238,
  `1.1875`: 237,
  `1.25`: 236,
  `1.3125`: 235,
  `1.375`: 234,
  `1.4375`: 233,
  `1.5`: 232,
  `1.5625`: 231,
  `1.625`: 230,
  `1.6875`: 229,
  `1.75`: 228,
  `1.8125`: 227,
  `1.875`: 226,
  `1.9375`: 225,
  `2`: 224,
  `2.0625`: 223,
  `2.125`: 222,
  `2.1875`: 221,
  `2.25`: 220,
  `2.3125`: 219,
  `2.375`: 218,
  `2.4375`: 217,
  `2.5`: 216,
  `2.5625`: 215,
  `2.625`: 214,
  `2.6875`: 213,
  `2.75`: 212,
  `2.8125`: 211,
  `2.875`: 210,
  `2.9375`: 209,
  `3`: 208,
  `3.0625`: 207,
  `3.125`: 206,
  `3.1875`: 205,
  `3.25`: 204,
  `3.3125`: 203,
  `3.375`: 202,
  `3.4375`: 201,
  `3.5`: 200,
}

/** O2 correction P72 of a WTC-A automat in %: four bits, signed, in tenths. */
enum _o2CorrectionLowGa {
  `-0.8`: 8,
  `-0.7`: 9,
  `-0.6`: 10,
  `-0.5`: 11,
  `-0.4`: 12,
  `-0.3`: 13,
  `-0.2`: 14,
  `-0.1`: 15,
  `0`: 0,
  `0.1`: 1,
  `0.2`: 2,
  `0.3`: 3,
  `0.4`: 4,
  `0.5`: 5,
  `0.6`: 6,
  `0.7`: 7,
}

/** Function of the outputs MFA (P13) and VA (P14) of a WTC-A automat; not the list of the WTC-GB. */
enum _outputFunctionGa {
  LiquefiedGasValve: 0,
  LockoutSignal: 1,
  FeedPumpBeforeDHW: 2,
  FeedPumpAfterDHW: 3,
  DHWPump: 4,
  CirculationPump: 5,
  HeatingPumpByRoomUnitProgram: 6,
  PumpByRoomUnit1: 7,
}

/** Function of the input H1 (P15) of a WTC-A automat. */
enum _inputH1FunctionGa {
  HeatingRelease: 0,
  HeatingReducedNormal: 1,
  NotUsed: 2,
  StandbyFrostProtection: 3,
}

/** Function of the input H2 (P17) of a WTC-A automat; SpecialLevel is heating with the special level. */
enum _inputH2FunctionGa {
  DHWRelease: 0,
  DHWReducedNormal: 1,
  SpecialLevel: 2,
  EmergencyStop: 3,
}

/**
 * Rating of a WTC-A automat in % (08.w.ga12, 08.w.ga315). The panel sets whole percents and stores percent x 2.55,
 * rounded down: those 101 raw values are named by their percent as the panel shows it. The
 * other raw values, which the panel does not set, are named by the vendor tool's formula, raw
 * x 0.390625 + 0.39, to one decimal (two for raw 4 and 250, whose one decimal would equal a
 * whole percent of another raw value). All 256, since ebusd shows the raw number for a value
 * missing from a list.
 */
enum _ratingPercent {
  `0`: 0,
  `0.8`: 1,
  `1`: 2,
  `1.6`: 3,
  `1.95`: 4,
  `2`: 5,
  `2.7`: 6,
  `3`: 7,
  `3.5`: 8,
  `3.9`: 9,
  `4`: 10,
  `4.7`: 11,
  `5`: 12,
  `5.5`: 13,
  `5.9`: 14,
  `6`: 15,
  `6.6`: 16,
  `7`: 17,
  `7.4`: 18,
  `7.8`: 19,
  `8`: 20,
  `8.6`: 21,
  `9`: 22,
  `9.4`: 23,
  `9.8`: 24,
  `10`: 25,
  `10.5`: 26,
  `10.9`: 27,
  `11`: 28,
  `11.7`: 29,
  `12`: 30,
  `12.5`: 31,
  `12.9`: 32,
  `13`: 33,
  `13.7`: 34,
  `14`: 35,
  `14.5`: 36,
  `14.8`: 37,
  `15`: 38,
  `15.6`: 39,
  `16`: 40,
  `16.4`: 41,
  `16.8`: 42,
  `17`: 43,
  `17.6`: 44,
  `18`: 45,
  `18.4`: 46,
  `18.7`: 47,
  `19`: 48,
  `19.5`: 49,
  `19.9`: 50,
  `20`: 51,
  `20.7`: 52,
  `21`: 53,
  `21.5`: 54,
  `21.9`: 55,
  `22`: 56,
  `22.7`: 57,
  `23`: 58,
  `23.4`: 59,
  `23.8`: 60,
  `24`: 61,
  `24.6`: 62,
  `25`: 63,
  `25.4`: 64,
  `25.8`: 65,
  `26`: 66,
  `26.6`: 67,
  `27`: 68,
  `27.3`: 69,
  `27.7`: 70,
  `28`: 71,
  `28.5`: 72,
  `29`: 73,
  `29.3`: 74,
  `29.7`: 75,
  `30`: 76,
  `30.5`: 77,
  `30.9`: 78,
  `31`: 79,
  `31.6`: 80,
  `32`: 81,
  `32.4`: 82,
  `32.8`: 83,
  `33`: 84,
  `33.6`: 85,
  `34`: 86,
  `34.4`: 87,
  `34.8`: 88,
  `35`: 89,
  `35.5`: 90,
  `36`: 91,
  `36.3`: 92,
  `36.7`: 93,
  `37`: 94,
  `37.5`: 95,
  `38`: 96,
  `38.3`: 97,
  `38.7`: 98,
  `39`: 99,
  `39.5`: 100,
  `39.8`: 101,
  `40`: 102,
  `40.6`: 103,
  `41`: 104,
  `41.4`: 105,
  `41.8`: 106,
  `42`: 107,
  `42.6`: 108,
  `43`: 109,
  `43.4`: 110,
  `43.7`: 111,
  `44`: 112,
  `44.5`: 113,
  `45`: 114,
  `45.3`: 115,
  `45.7`: 116,
  `46`: 117,
  `46.5`: 118,
  `47`: 119,
  `47.3`: 120,
  `47.7`: 121,
  `48`: 122,
  `48.4`: 123,
  `49`: 124,
  `49.2`: 125,
  `49.6`: 126,
  `50`: 127,
  `50.4`: 128,
  `50.8`: 129,
  `51`: 130,
  `51.6`: 131,
  `52`: 132,
  `52.3`: 133,
  `52.7`: 134,
  `53`: 135,
  `53.5`: 136,
  `54`: 137,
  `54.3`: 138,
  `54.7`: 139,
  `55`: 140,
  `55.5`: 141,
  `56`: 142,
  `56.2`: 143,
  `56.6`: 144,
  `57`: 145,
  `57.4`: 146,
  `58`: 147,
  `58.2`: 148,
  `58.6`: 149,
  `59`: 150,
  `59.4`: 151,
  `59.8`: 152,
  `60`: 153,
  `60.5`: 154,
  `61`: 155,
  `61.3`: 156,
  `61.7`: 157,
  `62`: 158,
  `62.5`: 159,
  `63`: 160,
  `63.3`: 161,
  `63.7`: 162,
  `64`: 163,
  `64.5`: 164,
  `65`: 165,
  `65.2`: 166,
  `65.6`: 167,
  `66`: 168,
  `66.4`: 169,
  `67`: 170,
  `67.2`: 171,
  `67.6`: 172,
  `68`: 173,
  `68.4`: 174,
  `69`: 175,
  `69.1`: 176,
  `69.5`: 177,
  `70`: 178,
  `70.3`: 179,
  `70.7`: 180,
  `71`: 181,
  `71.5`: 182,
  `72`: 183,
  `72.3`: 184,
  `72.7`: 185,
  `73`: 186,
  `73.4`: 187,
  `74`: 188,
  `74.2`: 189,
  `74.6`: 190,
  `75`: 191,
  `75.4`: 192,
  `76`: 193,
  `76.2`: 194,
  `76.6`: 195,
  `77`: 196,
  `77.3`: 197,
  `78`: 198,
  `78.1`: 199,
  `78.5`: 200,
  `79`: 201,
  `79.3`: 202,
  `79.7`: 203,
  `80`: 204,
  `80.5`: 205,
  `81`: 206,
  `81.2`: 207,
  `81.6`: 208,
  `82`: 209,
  `82.4`: 210,
  `83`: 211,
  `83.2`: 212,
  `83.6`: 213,
  `84`: 214,
  `84.4`: 215,
  `85`: 216,
  `85.2`: 217,
  `85.5`: 218,
  `86`: 219,
  `86.3`: 220,
  `87`: 221,
  `87.1`: 222,
  `87.5`: 223,
  `88`: 224,
  `88.3`: 225,
  `89`: 226,
  `89.1`: 227,
  `89.5`: 228,
  `90`: 229,
  `90.2`: 230,
  `90.6`: 231,
  `91`: 232,
  `91.4`: 233,
  `92`: 234,
  `92.2`: 235,
  `92.6`: 236,
  `93`: 237,
  `93.4`: 238,
  `94`: 239,
  `94.1`: 240,
  `94.5`: 241,
  `95`: 242,
  `95.3`: 243,
  `96`: 244,
  `96.1`: 245,
  `96.5`: 246,
  `97`: 247,
  `97.3`: 248,
  `98`: 249,
  `98.05`: 250,
  `98.4`: 251,
  `99`: 252,
  `99.2`: 253,
  `99.6`: 254,
  `100`: 255,
}

enum _faultKind {
  fault: 0,
  warning: 1,
}

/** ionisation signal */
@divisor(10)
scalar ionisation extends UCH;

/**
 * One slot of the fault history of the boiler automat: the fault and the operating values
 * at the moment it occurred. The six slots form a ring, see FaultHistoryPointer.
 */
@inherit(memr)
model FaultHistorySlot {
  /** fault number */
  Number: BI0_7;

  /** fault (F) or warning (W) */
  @values(_faultKind)
  Kind: BI7;

  /** operating phase */
  OperatingPhase: operatingPhase;

  /** burner load */
  Load: percent0;

  /** set speed of the PWM pump */
  PumpSpeed: percent0;

  /** boiler temperature */
  BoilerTemp: temp0;

  /** flue gas temperature */
  FlueGasTemp: temp0;

  /** ionisation signal */
  Ionisation: ionisation;

  /** return temperature */
  ReturnTemp: temp0;
}

/**
 * Address of the last byte written to the fault history. The slot that ends at this address
 * holds the most recent fault (slot 1 ends at 0x0209, slot 6 at 0x0231).
 */
@inherit(memr)
model FaultHistoryPointer {
  value: UIN;
}

/**
 * Counters of the boiler automat, read in one memory read of EEPROM 0x01e6 to 0x01ed.
 */
@inherit(memr)
@ext(0x26, 0x06, 0x01, 0x72, 0xe6)
model Counters {
  /** hours with mains on */
  @unit("h")
  OperatingHours: U3N;

  /** burner operating hours */
  BurnerHours: hours;

  // The boiler display's info value i42 shows this count divided by 1024 (183 for 187743 on one
  // boiler, 136 for 139472 on the other, 2026-11-29), where the manual says thousands; the
  // count itself is the bus value.
  /** burner starts */
  BurnerStarts: U3N;
}

/*
 * Fault counters of the boiler automat, one per fault number, two bytes each, in EEPROM
 * 0x0196 to 0x01d7 by descending number. The number is the one of the fault history; a
 * number the manual lists both as a warning (W) and as a fault (F) has one counter only.
 * Read in items of at most 10 bytes: an answer of 12 data bytes that are all zero was lost
 * most of the time on the bus, one of 10 never. The first byte of each answer is kept as a
 * field through the shared `memr` base, like the other memory reads.
 */

/** Fault counters, EEPROM 0x0196 to 0x019f. */
@inherit(memr)
@ext(0xe2, 0x06, 0x01, 0x92, 0x96)
model FaultCounters1 {
  /** W57/F57: communication between the automat and its operating unit faulty */
  Code57: UIN;

  /** F55: reset too often */
  Code55: UIN;

  /** F53: supply voltage or mains frequency out of tolerance */
  Code53: UIN;

  /** F52: burner data record error */
  Code52: UIN;

  /** F51: boiler data record error */
  Code51: UIN;
}

/** Fault counters, EEPROM 0x01a0 to 0x01a9. */
@inherit(memr)
@ext(0xd4, 0x06, 0x01, 0x92, 0xa0)
model FaultCounters2 {
  /** F49: input H2 closed while set for a condensate lifting unit */
  Code49: UIN;

  /** W48/F48: run time of the flue gas damper exceeded */
  Code48: UIN;

  /** W47: gas pressure too low */
  Code47: UIN;

  /** F46: pressure on the flue gas side too high */
  Code46: UIN;

  /** F45: air pressure switch does not switch */
  Code45: UIN;
}

/** Fault counters, EEPROM 0x01aa to 0x01b3. */
@inherit(memr)
@ext(0xde, 0x06, 0x01, 0x92, 0xaa)
model FaultCounters3 {
  /** F44: fan standstill check failed */
  Code44: UIN;

  /** F43: fan does not reach the requested speed */
  Code43: UIN;

  /** F41: gas valve leaking */
  Code41: UIN;

  /** W39: de-coupling sensor defective */
  Code39: UIN;

  /** F38: flue gas pressure switch does not release at the fan standstill check */
  Code38: UIN;
}

/** Fault counters, EEPROM 0x01b4 to 0x01bd. */
@inherit(memr)
@ext(0xc0, 0x06, 0x01, 0x92, 0xb4)
model FaultCounters4 {
  /** F37: return sensor defective */
  Code37: UIN;

  /** F36: water pressure too low */
  Code36: UIN;

  /** F35: flow sensor defective */
  Code35: UIN;

  /** W34: hot-water sensor defective */
  Code34: UIN;

  /** W33: outside sensor defective */
  Code33: UIN;
}

/** Fault counters, EEPROM 0x01be to 0x01c7. */
@inherit(memr)
@ext(0xca, 0x06, 0x01, 0x92, 0xbe)
model FaultCounters5 {
  /** F32: air pressure switch not in its rest position */
  Code32: UIN;

  /** F31: flue gas sensor defective */
  Code31: UIN;

  /** F30: sensor of the safety temperature limiter defective */
  Code30: UIN;

  /** W24: input H2 closed while set as a lockout input */
  Code24: UIN;

  /** F23: flame signal without a flame */
  Code23: UIN;
}

/** Fault counters, EEPROM 0x01c8 to 0x01d1. */
@inherit(memr)
@ext(0xbc, 0x06, 0x01, 0x92, 0xc8)
model FaultCounters6 {
  /** W22: flame lost during operation */
  Code22: UIN;

  /** W21/F21: no flame at burner start */
  Code21: UIN;

  /** W18/F18: difference between limiter and flow temperature too large */
  Code18: UIN;

  /** W16: flue gas temperature too high */
  Code16: UIN;

  /** W15/F15: difference between flow and return temperature too large */
  Code15: UIN;
}

/** Fault counters, EEPROM 0x01d2 to 0x01d7. */
@inherit(memr)
@ext(0x2e, 0x06, 0x01, 0x52, 0xd2)
model FaultCounters7 {
  /** W14: temperature at the safety limiter rises too fast */
  Code14: UIN;

  /** W12: temperature at the safety limiter, flow or return sensor above 95 °C */
  Code12: UIN;

  /** F11: temperature at the safety limiter above 105 °C */
  Code11: UIN;
}

/** temperature, -40 when the sensor is not fitted */
@unit("°C")
scalar temp0s extends SCH;

/**
 * Temperatures measured by the boiler automat, read in one memory read of the RAM bytes
 * 0x62, 0x63, 0x68 and 0x6c.
 */
@inherit(memr)
@ext(0x40, 0x11, 0x62, 0x01, 0x68, 0x01, 0x6c)
model Temperatures {
  /** return temperature */
  ReturnTemp: temp0s;

  /** flue gas temperature */
  FlueGasTemp: temp0s;

  /** boiler flow temperature */
  SupplyTemp: temp0s;

  /** outside temperature */
  OutsideTemp: temp0s;
}

/**
 * Burner load, flame signal and pump speed of the boiler automat, read in one memory read of
 * the XRAM bytes 0xb2 and 0xd5 and the RAM byte 0xed.
 */
@inherit(memr)
@ext(0xd1, 0x03, 0xb2, 0x03, 0xd5, 0x01, 0xed)
model Operation {
  /** burner load */
  Load: percent0;

  /** ionisation signal */
  @unit("µA")
  Ionisation: ionisation;

  /** set speed of the PWM pump */
  PumpSpeed: percent0;
}

/**
 * Fan of the boiler automat, read in one memory read of the XRAM byte 0xde and the RAM bytes
 * 0x77 and 0x7e. The fan runs only while the burner is in ignition or operation; all three read
 * zero when the burner is idle. The actual speed is in revolutions per second: the boiler
 * display shows six times its value as info value i23, which the manual gives in 1/min x 10
 * (23 on the bus, 138 on the display, 1380 1/min). The set speed reads within a few units of
 * it while the burner runs.
 */
@inherit(memr)
@ext(0x56, 0x03, 0xde, 0x01, 0x77, 0x01, 0x7e)
model FanOperation {
  /** set fan speed */
  @unit("1/s")
  FanSpeedSet: UCH;

  /** actual fan speed in 1/s (info value i23 shows six times this value) */
  @unit("1/s")
  FanSpeedActual: UCH;

  /** fan PWM drive */
  FanPWM: percent0;
}

// RAM 0x27 and 0x2b hold the input and output bits the vendor tool plots in its graph window,
// one byte each; the tool reads them with these one-item requests. The bit numbers were tied to
// a start, a run and a stop of a burner read byte by byte; the bit layout of the tool's symbol
// table does not give them (it puts MFA1 at bit 1 of the outputs, which is the ignition by
// the bus). Bits that never moved, or whose meaning was not established, keep a neutral name.
// Evidence: automat-statistics-inventory (section 5), boiler-firing-values.

/**
 * Input bits of the boiler automat, RAM 0x27. Firing: 0xdd; pre-purge: 0x9f or 0x1f; idle: 0xad.
 */
@inherit(memr)
@ext(0x7b, 0x01, 0x27)
model Inputs {
  /** never seen to change, set on a running and on an idle burner */
  Ukn0: BI0;

  /** air pressure switch: closed while the fan runs at pre-purge or post-purge speed, open at the low firing speed and at rest */
  @values(_onoff)
  AirPressureSwitch: BI1;

  /** never seen to change, set on a running and on an idle burner */
  Ukn2: BI2;

  /** never seen to change, set on a running and on an idle burner */
  Ukn3: BI3;

  // Bits 4 and 5: both clear for one reading at each change. H1 and H2 by the vendor's symbols; they swapped on two
  // boilers with a damper (P13 = 9) at every start and stop read.
  /** input H1; with a flue gas damper its feedback "open", on through a burner cycle and its post-purge */
  @values(_onoff)
  InputH1: BI4;

  /** input H2; with a flue gas damper its feedback "closed", on at rest */
  @values(_onoff)
  InputH2: BI5;

  /** flame: on from the ignition to the first step of the stop */
  @values(_onoff)
  Flame: BI6;

  /** clear around the start and the stop of a burner cycle, toggling in the pre-purge; set while firing and at rest */
  Ukn7: BI7;
}

/**
 * Output bits of the boiler automat, RAM 0x2b. Firing: 0xfd; ignition: 0xff; pre-purge:
 * 0xf0; idle: 0x80, deep idle: 0x00.
 */
@inherit(memr)
@ext(0x77, 0x01, 0x2b)
model Outputs {
  // Bits 0, 2 and 3 switch together at the ignition and at the stop: the gas valve outputs.
  // Which one drives which valve is not separated.
  /** gas valve group, bit 0: on from the ignition to the first step of the stop, with bits 2 and 3 */
  @values(_onoff)
  GasValvesBit0: BI0;

  /** ignition: on for a few seconds at the start of the flame */
  @values(_onoff)
  Ignition: BI1;

  /** gas valve group, bit 2: on from the ignition to the first step of the stop, with bits 0 and 3 */
  @values(_onoff)
  GasValvesBit2: BI2;

  /** gas valve group, bit 3: on from the ignition to the first step of the stop, with bits 0 and 2 */
  @values(_onoff)
  GasValvesBit3: BI3;

  /** multi-function output MFA1: on from the start of a burner cycle to the end of its post-purge */
  @values(_onoff)
  MFA1: BI4;

  // Bits 5 and 6 were only seen to change together; the vendor's symbols say which is which.
  /** multi-function output MFA2: on from the start of a burner cycle to about a minute after its post-purge as a feed pump (P14) */
  @values(_onoff)
  MFA2: BI5;

  /** pump of the boiler: on from the start of a burner cycle to about a minute after its post-purge */
  @values(_onoff)
  Pump: BI6;

  /** on while the boiler is in standby and through every burner cycle, off in deep idle */
  Ukn7: BI7;
}

/*
 * Parameters of the heating-specialist level of the boiler automat (P12 to P70 of the boiler
 * manual), read only, with the five memory reads of EEPROM 0x1b to 0x51 the vendor tool sends
 * for its "Heating specialist" tab. A byte is a field here when the tool displays its value as
 * one parameter and names it in its developer window; the other bytes are skipped (controller
 * parts, limits and option bits no parameter displays, and parameters that display 0).
 */

/** Heating-specialist parameters, EEPROM 0x1b to 0x26. */
@inherit(memr)
@ext(0xdf, 0xb2, 0x1b)
model InstallerParameters1 {
  /** maximum flow temperature (parameter P31) */
  SupplyMaxTemp: temp0;

  /** minimum flow temperature (parameter P30) */
  SupplyMinTemp: temp0;

  // The first of these five bytes, EEPROM 0x1d, holds parameter P32 in its low nibble, in K
  // (0x44 reads 4; changed to 5 on a boiler display and back, 0x45 and 0x44, 2026-11-29); the
  // high nibble (4 here) did not move and is not identified. Not exposed: a nibble would split
  // an ignored field of a published message.
  @maxLength(5)
  ign1: IGN;

  /** special level in heating operation (parameter P18) */
  SpecialLevelTemp: temp0;

  @maxLength(1)
  ign2: IGN;

  /** service interval, in burner hours (parameter P70) */
  @unit("h")
  @factor(100)
  ServiceInterval: UCH;

  @maxLength(1)
  ign3: IGN;

  /** ignition rating (parameter P35) */
  IgnitionLoad: percent0;
}

/** Heating-specialist parameters, EEPROM 0x27 to 0x32. */
@inherit(memr)
@ext(0xe3, 0xb2, 0x27)
model InstallerParameters2 {
  @maxLength(2)
  ign1: IGN;

  /** flue gas temperature at which the burner is switched off (parameter P33) */
  FlueGasSafetyTemp: temp0;

  @maxLength(3)
  ign2: IGN;

  /** minimum boiler rating (parameter P36) */
  LoadMin: percent0;

  @maxLength(1)
  ign3: IGN;

  /** maximum rating in heating operation (parameter P37) */
  LoadMaxHeating: percent0;

  @maxLength(1)
  ign4: IGN;

  /** minimum pump rating in heating operation (parameter P44) */
  PumpLoadMin: percent0;

  /** maximum pump rating in heating operation (parameter P45) */
  PumpLoadMax: percent0;
}

/** Heating-specialist parameters, EEPROM 0x33 to 0x3e. */
@inherit(memr)
@ext(0xf7, 0xb2, 0x33)
model InstallerParameters3 {
  // The first of these two bytes, EEPROM 0x33, holds parameter P49 in its low five bits, in steps
  // of 2 s: read by InstallerParameters6, since a field here would split an ignored field of a
  // published message. The bits above did not move with it and are not identified.
  @maxLength(2)
  ign1: IGN;

  /** flow to return temperature difference of the pump control (parameter P48) */
  @unit("K")
  FlowReturnDiffTemp: UCH;

  @maxLength(2)
  ign2: IGN;

  // EEPROM 0x38, low seven bits: changed from 1 to 2 on a boiler display and back, 0x01 and 0x02
  // followed, 2026-11-29. Bit 7 is P40, read by InstallerParameters6: as a whole byte this field
  // showed 128 min too much with the pump in continuous run.
  /** pump run-on time after heating operation (parameter P41) */
  @unit("min")
  PumpRunOnHeating: BI0_7;

  @maxLength(3)
  ign3: IGN;

  /** flow temperature excess while the hot water is loaded (parameter P50) */
  @unit("K")
  DHWBoostTemp: UCH;

  @maxLength(2)
  ign4: IGN;
}

/** Heating-specialist parameters, EEPROM 0x3f to 0x4a. */
@inherit(memr)
@ext(0xfb, 0xb2, 0x3f)
model InstallerParameters4 {
  /** maximum rating in hot-water operation (parameter P38) */
  LoadMaxDHW: percent0;

  /** pump rating in hot-water operation (parameter P46) */
  PumpLoadDHW: percent0;

  /** pump run-on time after hot-water operation (parameter P42) */
  @unit("min")
  PumpRunOnDHW: UCH;

  @maxLength(9)
  ign1: IGN;
}

/**
 * Heating-specialist parameters, EEPROM 0x4b to 0x51 and the bytes 0x44 and 0x37, the last
 * read of the vendor tool's tab.
 */
@inherit(memr)
@ext(0xab, 0x62, 0x4b, 0x02, 0x44, 0x02, 0x37)
model InstallerParameters5 {
  @maxLength(1)
  ign1: IGN;

  /** address of the boiler in the cascade (parameter P12): 1 for boiler A, 2 for boiler B */
  BoilerAddress: UCH;

  // The fifth of these seven bytes (the seventh data byte of the answer, EEPROM 0x51) is the
  // check byte of the block 0x1b to 0x50: it changed with each of three one-step changes (P41,
  // P49, P32) and returned to its value with each restore, 2026-11-29, and it is recomputed
  // from the 54 bytes in every recorded read of the block (start at 0; per byte, shift left by
  // one bit, XOR 0x21 on overflow, XOR the byte; stored value = 0xff minus the result). A
  // parameter written without updating it would not match it.
  @maxLength(7)
  ign2: IGN;
}

/*
 * One setting of the block EEPROM 0x1b to 0x50, read by itself and written together with the check byte
 * of the block (EEPROM 0x51) in one telegram: 50 01, groups of area (2, EEPROM), address and byte, sent to
 * the master address of the automat, which answers the writer with a telegram of its own (50 02).
 * Evidence bc-p32-memory-write-2027-01-01. The level boiler hides the write from every client that is not
 * granted it. It must not be sent alone: a check byte that does not fit the other 53 bytes may lock the
 * boiler (fault 51). The bridge reads the whole block, computes the byte, writes once and reads back.
 */

/** flow switching difference (parameter P32), EEPROM 0x1d, low nibble; the high one is not identified */
@wcrc(0x02, 0x1d)
model SupplySwitchDiff {
  /** flow switching difference (parameter P32) */
  @unit("K")
  value?: BI0_4;

  /** the whole byte of the setting, its other bits as they were */
  @out(true)
  StoredByte: UCH;

  /** area and address of the check byte */
  @maxLength(2)
  @out(true)
  @constValue("0251")
  CheckAddress: HEX;

  /** check byte of the block with the new byte */
  @out(true)
  CheckByte: UCH;
}

/*
 * The other settings of the block that share the telegram of P32, one model each. Not written on a boiler
 * yet: the telegram, the block and its check byte are those of P32, the byte, the coding and the limits those of
 * the records bc-installer-parameters, bc-packed-parameters and bc-packed-parameters-simulator-2026-12-24.
 * Left out: gas, combustion and flue gas, burner rating, frost protection, address, eBUS supply, inputs, outputs.
 */

/** maximum flow temperature (parameter P31) */
@wcrc(0x02, 0x1b)
model BoilerSupplyMaxTemp {
  /** maximum flow temperature (parameter P31) */
  value?: temp0;

  /** the whole byte of the setting, its other bits as they were */
  @out(true)
  StoredByte: UCH;

  /** area and address of the check byte */
  @maxLength(2)
  @out(true)
  @constValue("0251")
  CheckAddress: HEX;

  /** check byte of the block with the new byte */
  @out(true)
  CheckByte: UCH;
}

/** minimum flow temperature (parameter P30) */
@wcrc(0x02, 0x1c)
model BoilerSupplyMinTemp {
  /** minimum flow temperature (parameter P30) */
  value?: temp0;

  /** the whole byte of the setting, its other bits as they were */
  @out(true)
  StoredByte: UCH;

  /** area and address of the check byte */
  @maxLength(2)
  @out(true)
  @constValue("0251")
  CheckAddress: HEX;

  /** check byte of the block with the new byte */
  @out(true)
  CheckByte: UCH;
}

/** special level in heating operation (parameter P18) */
@wcrc(0x02, 0x22)
model SpecialLevelTemp {
  /** special level in heating operation (parameter P18) */
  value?: temp0;

  /** the whole byte of the setting, its other bits as they were */
  @out(true)
  StoredByte: UCH;

  /** area and address of the check byte */
  @maxLength(2)
  @out(true)
  @constValue("0251")
  CheckAddress: HEX;

  /** check byte of the block with the new byte */
  @out(true)
  CheckByte: UCH;
}

/** outside sensor correction (parameter P20) */
@wcrc(0x02, 0x23)
model OutsideTempCorrection {
  /** outside sensor correction (parameter P20) */
  @unit("K")
  value?: SCH;

  /** the whole byte of the setting, its other bits as they were */
  @out(true)
  StoredByte: UCH;

  /** area and address of the check byte */
  @maxLength(2)
  @out(true)
  @constValue("0251")
  CheckAddress: HEX;

  /** check byte of the block with the new byte */
  @out(true)
  CheckByte: UCH;
}

/** service interval, in burner hours (parameter P70) */
@wcrc(0x02, 0x24)
model ServiceInterval {
  /** service interval, in burner hours (parameter P70) */
  @unit("h")
  @factor(100)
  value?: UCH;

  /** the whole byte of the setting, its other bits as they were */
  @out(true)
  StoredByte: UCH;

  /** area and address of the check byte */
  @maxLength(2)
  @out(true)
  @constValue("0251")
  CheckAddress: HEX;

  /** check byte of the block with the new byte */
  @out(true)
  CheckByte: UCH;
}

/** minimum pump rating in heating operation (parameter P44) */
@wcrc(0x02, 0x31)
model PumpLoadMin {
  /** minimum pump rating in heating operation (parameter P44) */
  value?: percent0;

  /** the whole byte of the setting, its other bits as they were */
  @out(true)
  StoredByte: UCH;

  /** area and address of the check byte */
  @maxLength(2)
  @out(true)
  @constValue("0251")
  CheckAddress: HEX;

  /** check byte of the block with the new byte */
  @out(true)
  CheckByte: UCH;
}

/** maximum pump rating in heating operation (parameter P45) */
@wcrc(0x02, 0x32)
model PumpLoadMax {
  /** maximum pump rating in heating operation (parameter P45) */
  value?: percent0;

  /** the whole byte of the setting, its other bits as they were */
  @out(true)
  StoredByte: UCH;

  /** area and address of the check byte */
  @maxLength(2)
  @out(true)
  @constValue("0251")
  CheckAddress: HEX;

  /** check byte of the block with the new byte */
  @out(true)
  CheckByte: UCH;
}

/** interval of the pump control (parameter P49) */
@wcrc(0x02, 0x33)
model PumpControlInterval {
  /** interval of the pump control (parameter P49) */
  @values(_pumpControlInterval)
  @unit("s")
  value?: BI0_5;

  /** the whole byte of the setting, its other bits as they were */
  @out(true)
  StoredByte: UCH;

  /** area and address of the check byte */
  @maxLength(2)
  @out(true)
  @constValue("0251")
  CheckAddress: HEX;

  /** check byte of the block with the new byte */
  @out(true)
  CheckByte: UCH;
}

/** flow to return temperature difference of the pump control (parameter P48) */
@wcrc(0x02, 0x35)
model FlowReturnDiffTemp {
  /** flow to return temperature difference of the pump control (parameter P48) */
  @unit("K")
  value?: UCH;

  /** the whole byte of the setting, its other bits as they were */
  @out(true)
  StoredByte: UCH;

  /** area and address of the check byte */
  @maxLength(2)
  @out(true)
  @constValue("0251")
  CheckAddress: HEX;

  /** check byte of the block with the new byte */
  @out(true)
  CheckByte: UCH;
}

/*
 * P40 shares its byte with P41: ebusd takes one message for a request, so this one asks for the check byte of the
 * block besides, and has no write line. The bridge writes it by that of PumpRunOnHeating.
 */
/** continuous run of the pump in heating operation (parameter P40) */
@wcrc(0x02, 0x38, 0x02, 0x51)
model PumpContinuous {
  /** continuous run of the pump in heating operation (parameter P40) */
  @values(_onoff)
  value: BI7;

  @maxLength(1)
  ign1: IGN;
}

/** pump run-on time after heating operation (parameter P41) */
@wcrc(0x02, 0x38)
model PumpRunOnHeating {
  /** pump run-on time after heating operation (parameter P41) */
  @unit("min")
  value?: BI0_7;

  /** the whole byte of the setting, its other bits as they were */
  @out(true)
  StoredByte: UCH;

  /** area and address of the check byte */
  @maxLength(2)
  @out(true)
  @constValue("0251")
  CheckAddress: HEX;

  /** check byte of the block with the new byte */
  @out(true)
  CheckByte: UCH;
}

/** hot-water switching difference (parameter P51), as the panel shows it */
@wcrc(0x02, 0x3b)
model DHWSwitchDiff {
  /** hot-water switching difference (parameter P51), as the panel shows it */
  @values(_dhwSwitchDiffGb)
  @unit("K")
  value?: BI4_4;

  /** the whole byte of the setting, its other bits as they were */
  @out(true)
  StoredByte: UCH;

  /** area and address of the check byte */
  @maxLength(2)
  @out(true)
  @constValue("0251")
  CheckAddress: HEX;

  /** check byte of the block with the new byte */
  @out(true)
  CheckByte: UCH;
}

/** flow temperature excess while the hot water is loaded (parameter P50) */
@wcrc(0x02, 0x3c)
model DHWBoostTemp {
  /** flow temperature excess while the hot water is loaded (parameter P50) */
  @unit("K")
  value?: UCH;

  /** the whole byte of the setting, its other bits as they were */
  @out(true)
  StoredByte: UCH;

  /** area and address of the check byte */
  @maxLength(2)
  @out(true)
  @constValue("0251")
  CheckAddress: HEX;

  /** check byte of the block with the new byte */
  @out(true)
  CheckByte: UCH;
}

/** pump rating in hot-water operation (parameter P46) */
@wcrc(0x02, 0x40)
model PumpLoadDHW {
  /** pump rating in hot-water operation (parameter P46) */
  value?: percent0;

  /** the whole byte of the setting, its other bits as they were */
  @out(true)
  StoredByte: UCH;

  /** area and address of the check byte */
  @maxLength(2)
  @out(true)
  @constValue("0251")
  CheckAddress: HEX;

  /** check byte of the block with the new byte */
  @out(true)
  CheckByte: UCH;
}

/** pump run-on time after hot-water operation (parameter P42) */
@wcrc(0x02, 0x41)
model PumpRunOnDHW {
  /** pump run-on time after hot-water operation (parameter P42) */
  @unit("min")
  value?: UCH;

  /** the whole byte of the setting, its other bits as they were */
  @out(true)
  StoredByte: UCH;

  /** area and address of the check byte */
  @maxLength(2)
  @out(true)
  @constValue("0251")
  CheckAddress: HEX;

  /** check byte of the block with the new byte */
  @out(true)
  CheckByte: UCH;
}

/** mode of the pump control (parameter P43) */
@wcrc(0x02, 0x4b)
model PumpControlMode {
  /** mode of the pump control (parameter P43) */
  @values(_pumpControlMode)
  value?: BI6_2;

  /** the whole byte of the setting, its other bits as they were */
  @out(true)
  StoredByte: UCH;

  /** area and address of the check byte */
  @maxLength(2)
  @out(true)
  @constValue("0251")
  CheckAddress: HEX;

  /** check byte of the block with the new byte */
  @out(true)
  CheckByte: UCH;
}

/** burner short-cycle lock (parameter P34): 0 where the panel shows --- */
@wcrc(0x02, 0x1e)
model BurnerBlockingTime {
  /** burner short-cycle lock (parameter P34): 0 where the panel shows --- */
  @unit("min")
  value?: UCH;

  /** the whole byte of the setting, its other bits as they were */
  @out(true)
  StoredByte: UCH;

  /** area and address of the check byte */
  @maxLength(2)
  @out(true)
  @constValue("0251")
  CheckAddress: HEX;

  /** check byte of the block with the new byte */
  @out(true)
  CheckByte: UCH;
}

/** function of the output MFA2 (parameter P14) */
@wcrc(0x02, 0x48)
model FunctionMFA2 {
  /** function of the output MFA2 (parameter P14) */
  @values(_boilerOutputFunction)
  value?: BI4_4;

  /** the whole byte of the setting, its other bits as they were */
  @out(true)
  StoredByte: UCH;

  /** area and address of the check byte */
  @maxLength(2)
  @out(true)
  @constValue("0251")
  CheckAddress: HEX;

  /** check byte of the block with the new byte */
  @out(true)
  CheckByte: UCH;
}

/** function of the output VA1 (parameter P15) */
@wcrc(0x02, 0x49)
model FunctionVA1 {
  /** function of the output VA1 (parameter P15) */
  @values(_boilerOutputVA1Function)
  value?: BI0_4;

  /** the whole byte of the setting, its other bits as they were */
  @out(true)
  StoredByte: UCH;

  /** area and address of the check byte */
  @maxLength(2)
  @out(true)
  @constValue("0251")
  CheckAddress: HEX;

  /** check byte of the block with the new byte */
  @out(true)
  CheckByte: UCH;
}

/** function of the input H1 (parameter P16) */
@wcrc(0x02, 0x47)
model FunctionH1 {
  /** function of the input H1 (parameter P16) */
  @values(_boilerInputH1Function)
  value?: BI0_4;

  /** the whole byte of the setting, its other bits as they were */
  @out(true)
  StoredByte: UCH;

  /** area and address of the check byte */
  @maxLength(2)
  @out(true)
  @constValue("0251")
  CheckAddress: HEX;

  /** check byte of the block with the new byte */
  @out(true)
  CheckByte: UCH;
}

/*
 * P17 shares its byte with P16 and goes by the write line of FunctionH1, as P40 by that of P41.
 */
/** function of the input H2 (parameter P17) */
@wcrc(0x02, 0x47, 0x02, 0x51)
model FunctionH2 {
  /** function of the input H2 (parameter P17) */
  @values(_boilerInputH2Function)
  value: BI4_4;

  @maxLength(1)
  ign1: IGN;
}

/*
 * P13 shares its byte with P14 and goes by the write line of FunctionMFA2, as P40 by that of P41.
 */
/** function of the output MFA1 (parameter P13) */
@wcrc(0x02, 0x48, 0x02, 0x51)
model FunctionMFA1 {
  /** function of the output MFA1 (parameter P13) */
  @values(_boilerOutputFunction)
  value: BI0_4;

  @maxLength(1)
  ign1: IGN;
}

/*
 * P47 shares its byte with P43 and goes by the write line of PumpControlMode, as P40 by that of P41. The vendor tool
 * reads three bits; the manual goes up to 12 K, and how more than 7 is stored is not known.
 */
/** control difference at the low-loss header or the plate heat exchanger (parameter P47) */
@wcrc(0x02, 0x4b, 0x02, 0x51)
model PumpControlDiff {
  /** control difference at the low-loss header or the plate heat exchanger (parameter P47) */
  @unit("K")
  value: BI0_3;

  @maxLength(1)
  ign1: IGN;
}

/** frost protection of the installation (parameter P23) */
@wcrc(0x02, 0x42)
model BoilerFrostProtectionTemp {
  /** frost protection of the installation (parameter P23) */
  @values(_frostProtectionGb)
  @unit("°C")
  value?: BI0_5;

  /** the whole byte of the setting, its other bits as they were */
  @out(true)
  StoredByte: UCH;

  /** area and address of the check byte */
  @maxLength(2)
  @out(true)
  @constValue("0251")
  CheckAddress: HEX;

  /** check byte of the block with the new byte */
  @out(true)
  CheckByte: UCH;
}

/** minimum boiler rating (parameter P36) */
@wcrc(0x02, 0x2d)
model LoadMin {
  /** minimum boiler rating (parameter P36) */
  value?: percent0;

  /** the whole byte of the setting, its other bits as they were */
  @out(true)
  StoredByte: UCH;

  /** area and address of the check byte */
  @maxLength(2)
  @out(true)
  @constValue("0251")
  CheckAddress: HEX;

  /** check byte of the block with the new byte */
  @out(true)
  CheckByte: UCH;
}

/** maximum rating in heating operation (parameter P37) */
@wcrc(0x02, 0x2f)
model LoadMaxHeating {
  /** maximum rating in heating operation (parameter P37) */
  value?: percent0;

  /** the whole byte of the setting, its other bits as they were */
  @out(true)
  StoredByte: UCH;

  /** area and address of the check byte */
  @maxLength(2)
  @out(true)
  @constValue("0251")
  CheckAddress: HEX;

  /** check byte of the block with the new byte */
  @out(true)
  CheckByte: UCH;
}

/** maximum rating in hot-water operation (parameter P38) */
@wcrc(0x02, 0x3f)
model LoadMaxDHW {
  /** maximum rating in hot-water operation (parameter P38) */
  value?: percent0;

  /** the whole byte of the setting, its other bits as they were */
  @out(true)
  StoredByte: UCH;

  /** area and address of the check byte */
  @maxLength(2)
  @out(true)
  @constValue("0251")
  CheckAddress: HEX;

  /** check byte of the block with the new byte */
  @out(true)
  CheckByte: UCH;
}

/** rating during the heating delay (parameter A14) */
@wcrc(0x02, 0x2e)
model LoadHeatingDelay {
  /** rating during the heating delay (parameter A14) */
  value?: percent0;

  /** the whole byte of the setting, its other bits as they were */
  @out(true)
  StoredByte: UCH;

  /** area and address of the check byte */
  @maxLength(2)
  @out(true)
  @constValue("0251")
  CheckAddress: HEX;

  /** check byte of the block with the new byte */
  @out(true)
  CheckByte: UCH;
}

/** pump rating during pre-purge (parameter A33) */
@wcrc(0x02, 0x30)
model PumpLoadPrePurge {
  /** pump rating during pre-purge (parameter A33) */
  value?: percent0;

  /** the whole byte of the setting, its other bits as they were */
  @out(true)
  StoredByte: UCH;

  /** area and address of the check byte */
  @maxLength(2)
  @out(true)
  @constValue("0251")
  CheckAddress: HEX;

  /** check byte of the block with the new byte */
  @out(true)
  CheckByte: UCH;
}

/*
 * Manufacturer settings of the block EEPROM 0x02 to 0x17. The two requests are those the vendor
 * tool sends for its manufacturer tab, answered by both test boilers; the names and the raw values
 * are those the tool shows for a real boiler (evidence boiler-manufacturer-settings of the
 * workbench). Units and scales are not established: the values are raw.
 */

/** manufacturer settings of the boiler automat (S codes), EEPROM 0x02 to 0x0d, raw values */
@inherit(memr)
@ext(0xc6, 0xb2, 0x02)
model ManufacturerSettings1 {
  /** S01 restart option */
  @values(_onoff)
  Restart: BI0;

  /** S03 valve check option */
  @values(_onoff)
  ValveCheck: BI1;

  /** S02 air pressure switch checked during the pre-purge only */
  @values(_onoff)
  AirPressurePrePurgeOnly: BI2;

  /** option bit the tool does not show on its manufacturer tab */
  Ukn3: BI3;

  /** S42 boiler without air pressure switch: the bit set means none (vendor symbol OPTNOLDW) */
  @values(_onoff)
  NoAirPressureSwitch: BI4;

  /** S43 valve proving option */
  @values(_onoff)
  ValveProving: BI5;

  /** S41 gas pressure switch option */
  @values(_onoff)
  GasPressureSwitch: BI6;

  /** option bit the tool does not show on its manufacturer tab */
  Ukn7: BI7;

  /** S21 pre-purge time, raw */
  PrePurgeTime: UCH;

  /** S24 safety time, raw */
  SafetyTime: UCH;

  /** S23 post-purge time, raw */
  PostPurgeTime: UCH;

  /** S22 maximum stabilisation time, raw */
  StabilisationTimeMax: UCH;

  /** S52 pre-purge fan speed, raw */
  PrePurgeSpeed: UCH;

  /** S53 post-purge fan speed, raw */
  PostPurgeSpeed: UCH;

  /** fan configuration byte: S55 pulses per revolution in bits 5 and 6, fan speed sampling flag in bit 7, raw */
  FanConfig: UCH;

  /** S51 upper input limit of the maximum speed, raw */
  MaxSpeedInputLimit: UCH;

  /** limit of the maximum fan speed, no S code, raw */
  MaxSpeedLimit: UCH;

  /** S12 cut-out temperature of the safety temperature limiter, raw */
  STBCutOutTemp: UCH;

  /** S13 cut-out temperature of the temperature monitor, raw */
  TWCutOutTemp: UCH;
}

/** manufacturer settings of the boiler automat (S codes), EEPROM 0x0e to 0x17, raw values */
@inherit(memr)
@ext(0x09, 0xa2, 0x0e, 0x02, 0x2d)
model ManufacturerSettings2 {
  /** S32 ionisation threshold for flame on in operation, raw */
  IonisationOn: UCH;

  /** S33 ionisation threshold for flame off in operation, raw */
  IonisationOff: UCH;

  /** S31 ionisation threshold for flame on at the end of the stabilisation time, raw */
  IonisationStabilisationEnd: UCH;

  /** S44 test time of the valve proving at the pre-purge, raw */
  ValveProvingTimePrePurge: UCH;

  /** S45 test time of the valve proving at the post-purge, raw */
  ValveProvingTimePostPurge: UCH;

  /** LPG byte: S62 start load in bits 0 to 3, S61 load reduction in bits 4 to 7, raw */
  LPGLoad: UCH;

  /** S63 lower load increase in a cascade, raw */
  CascadeLoadIncrease: UCH;

  /** S64 upper load increase with a flue gas damper, raw */
  FlueGasDamperLoadIncrease: UCH;

  /** S34 maximum number of start attempts */
  StartAttemptsMax: UCH;

  /** S11 minimum load, raw */
  MinLoad: UCH;

  // EEPROM 0x18, the check byte of the block 0x02 to 0x17, and EEPROM 0x2d, not identified
  @maxLength(2)
  ign1: IGN;
}

/*
 * Parameters of the same block that share a byte with another one. The bits are those of the
 * vendor tool's symbol table for this automat, and each decodes both test boilers' bytes to the
 * value displayed for it (evidence bc-packed-parameters of the workbench). They stand in reads of
 * their own, so that no field of InstallerParameters1 to 5 moves. The bytes are on record from the
 * reads of those five; a request of these IDs has not been seen answered.
 * The bits of P11, P13, P16, P17, P20, P43 and P71 were found with the vendor tool on a simulated
 * bus (evidence bc-packed-parameters-simulator-2026-12-24).
 * Left out: P34, seen only as off; P10, whose bits are not established; P47 (EEPROM 0x4b, low
 * bits), of which the vendor tool shows three bits while the manual gives 1 to 12 K.
 */

/** Interval of the pump control (P49) in s: the raw value times 2. */
enum _pumpControlInterval {
  `2`: 1,
  `4`: 2,
  `6`: 3,
  `8`: 4,
  `10`: 5,
  `12`: 6,
  `14`: 7,
  `16`: 8,
  `18`: 9,
  `20`: 10,
  `22`: 11,
  `24`: 12,
  `26`: 13,
  `28`: 14,
  `30`: 15,
  `32`: 16,
  `34`: 17,
  `36`: 18,
  `38`: 19,
  `40`: 20,
  `42`: 21,
  `44`: 22,
  `46`: 23,
  `48`: 24,
  `50`: 25,
  `52`: 26,
  `54`: 27,
  `56`: 28,
  `58`: 29,
  `60`: 30,
  `62`: 31,
}

/** Hot-water switching difference (P51) of a WTC-GB in K, as the display shows it. */
enum _dhwSwitchDiffGb {
  `-3`: 3,
  `-4`: 4,
  `-5`: 5,
  `-6`: 6,
  `-7`: 7,
  `-8`: 8,
  `-9`: 9,
  `-10`: 10,
}

/** Frost protection temperature (P23) in °C: five bits, signed, plus 4. */
enum _frostProtectionGb {
  `-10`: 26,
  `-9`: 27,
  `-8`: 28,
  `-7`: 29,
  `-6`: 30,
  `-5`: 31,
  `-4`: 0,
  `-3`: 1,
  `-2`: 2,
  `-1`: 3,
  `0`: 4,
  `1`: 5,
  `2`: 6,
  `3`: 7,
  `4`: 8,
  `5`: 9,
  `6`: 10,
  `7`: 11,
  `8`: 12,
  `9`: 13,
  `10`: 14,
}

/** Function of the outputs MFA1 (P13), MFA2 (P14) and VA1 (P15) of a WTC-GB; 8 not for VA1. */
enum _boilerOutputFunction {
  OperationSignal: 0,
  FaultSignal: 1,
  FeedPump: 2,
  HeatingPump: 3,
  DHWPump: 4,
  CirculationPumpByRoomUnit: 6,
  HeatingPumpByRoomUnit: 7,
  ContinuousVoltage: 8,
}

/** Functions of the output VA1 (P15) a WTC-GB takes: those of MFA2 but the continuous voltage, as this contact is free of voltage. */
enum _boilerOutputVA1Function {
  OperationSignal: 0,
  FaultSignal: 1,
  FeedPump: 2,
  HeatingPump: 3,
  DHWPump: 4,
  CirculationPumpByRoomUnit: 6,
  HeatingPumpByRoomUnit: 7,
}

/** Heating-specialist parameters that share a byte, EEPROM 0x30 to 0x3b. */
@inherit(memr)
@ext(0xf4, 0xb2, 0x30)
model InstallerParameters6 {
  @maxLength(3)
  ign1: IGN;

  // EEPROM 0x33, low five bits: 0x62 and 0x63 with 4 s and 6 s on the display.
  /** interval of the pump control (parameter P49) */
  @values(_pumpControlInterval)
  @unit("s")
  PumpControlInterval: BI0_5;

  @maxLength(4)
  ign2: IGN;

  // EEPROM 0x38, bit 7; the other bits are P41, in InstallerParameters3.
  /** continuous run of the pump in heating operation (parameter P40) */
  @values(_onoff)
  PumpContinuous: BI7;

  @maxLength(2)
  ign3: IGN;

  /** hot-water switching difference (parameter P51), as the panel shows it */
  @values(_dhwSwitchDiffGb)
  @unit("K")
  DHWSwitchDiff: BI4_4;
}

/** Heating-specialist parameters that share a byte, EEPROM 0x3e to 0x49. */
@inherit(memr)
@ext(0xfa, 0xb2, 0x3e)
model InstallerParameters7 {
  @maxLength(4)
  ign1: IGN;

  /** frost protection of the installation (parameter P23) */
  @values(_frostProtectionGb)
  @unit("°C")
  FrostProtectionTemp: BI0_5;

  // EEPROM 0x47 holds P16 and P17, 0x48 also P13: in InstallerParameters9, on a condition.
  @maxLength(5)
  ign2: IGN;

  /** function of the output MFA2 (parameter P14) */
  @values(_boilerOutputFunction)
  FunctionMFA2: BI4_4;

  /** function of the output VA1 (parameter P15) */
  @values(_boilerOutputFunction)
  FunctionVA1: BI0_4;
}

/** Mode of the pump control (P43) of a WTC-GB: 1 to 4 on the display, in this order. */
enum _pumpControlMode {
  BurnerRating: 0,
  FlowReturnDifference: 1,
  LowLossHeader: 2,
  PlateHeatExchanger: 3,
}

/** Gas type (P11) of a WTC-GB; the flue gas damper has a bit of its own. */
enum _gasTypeGb {
  naturalGas: 0,
  liquefiedGas: 1,
}

/** Function of the input H1 (P16) of a WTC-GB: 0, 1 and 3 on the display, in this order. */
enum _boilerInputH1Function {
  HeatingRelease: 0,
  HeatingReducedNormal: 1,
  StandbyFrostProtection: 2,
}

/**
 * Function of the input H2 (P17) of a WTC-GB: 0, 2 and 3 on the display, in this order. The manual
 * also gives 5, condensate neutraliser; the vendor tool shows no text for the stored 7.
 */
enum _boilerInputH2Function {
  DHWRelease: 4,
  SpecialLevel: 5,
  BurnerLock: 6,
}

/** Heating-specialist parameters that share a byte, EEPROM 0x4b to 0x4e, and the byte 0x23. */
@inherit(memrBare)
@ext(0xf3, 0x32, 0x4b, 0x02, 0x23)
model InstallerParameters8 {
  // Same field as in memr, declared here because a condition can only name a field of its own model.
  // The conditions of InstallerParameters9 test it: an answer that is not valid (the number of bytes asked
  // for, then zeros) would read as "no flue gas damper".
  /** first answer byte: 0, or the number of bytes asked for when the data read 0 */
  FirstByte: UCH;

  // EEPROM 0x4b, bits 6 and 7; the low bits are P47.
  /** mode of the pump control (parameter P43) */
  @values(_pumpControlMode)
  PumpControlMode: BI6_2;

  @maxLength(2)
  ign1: IGN;

  /** eBUS supply (parameter P71) */
  @values(_onoff)
  EbusSupply: BI0;

  /** gas type (parameter P11) */
  @values(_gasTypeGb)
  GasType: BI1;

  // The second condition of InstallerParameters9 tests this field.
  /** flue gas damper (parameter P11) */
  @values(_onoff)
  FlueGasDamper: BI2;

  /** outside sensor correction (parameter P20) */
  @unit("K")
  OutsideTempCorrection: SCH;
}

/**
 * Functions chosen for MFA1, H1 and H2, EEPROM 0x47 and 0x48. With a flue gas damper (P11) the boiler
 * imposes 9, 4 and 4 whatever is stored: each boiler file reads this only without a damper.
 */
@inherit(memr)
@ext(0x4f, 0x12, 0x47)
model InstallerParameters9 {
  /** function of the input H1 (parameter P16) */
  @values(_boilerInputH1Function)
  FunctionH1: BI0_4;

  /** function of the input H2 (parameter P17) */
  @values(_boilerInputH2Function)
  FunctionH2: BI4_4;

  // EEPROM 0x48, low nibble; the high one is P14, in InstallerParameters7.
  /** function of the output MFA1 (parameter P13) */
  @values(_boilerOutputFunction)
  FunctionMFA1: BI0_4;
}

// Registers of the system manager, the modules and the room units: signed 16 bit, although most
// values are never negative. Such a device answers 0x8000 for a register it does not have or a
// value it does not hold; ebusd takes that as "no value" for SIN only, and shows 32768 or 3276.8
// for UIN, or an error where the setting has a range. ebusd looks for "no value" before it checks
// the range. UIN stays for a register that answers 0xffff (CurrentStartOptimisation).

// Signed tenths. A sensor register answers -100.0 when no sensor is fitted.
/** temperature */
@unit("°C")
@divisor(10)
scalar otemp10 extends SIN;

/** temperature difference */
@unit("K")
@divisor(10)
scalar diff10 extends SIN;

// Never negative; signed for the "no value" of the device, see otemp10.
/** temperature difference */
@unit("K")
@divisor(10)
scalar excess10 extends SIN;

/** seconds */
@unit("s")
scalar seconds extends UIN;

// The four below: percent, minutes, hours and seconds with the "no value" of these devices, see
// otemp10.
/** percent */
@unit("%")
scalar percent16 extends SIN;

/** minutes */
@unit("min")
scalar minutes16 extends SIN;

/** hours */
@unit("h")
scalar hours16 extends SIN;

/** seconds */
@unit("s")
scalar seconds16 extends SIN;

enum _enabled {
  Enabled: 0,
  Disabled: 1,
}

enum _weekday {
  Monday: 1,
  Tuesday: 2,
  Wednesday: 3,
  Thursday: 4,
  Friday: 5,
  Saturday: 6,
  Sunday: 7,
}

/** day of the week */
@values(_weekday)
scalar weekday extends SIN;

enum _month {
  January: 1,
  February: 2,
  March: 3,
  April: 4,
  May: 5,
  June: 6,
  July: 7,
  August: 8,
  September: 9,
  October: 10,
  November: 11,
  December: 12,
}

/** month of the year */
@values(_month)
scalar month extends SIN;

/**
 * One switch-time slot of a weekly program (read side): a start ("from") and stop ("to")
 * time, each with an enable flag. Read via the precomputed-CRC register base.
 */
@inherit(crcr)
model SwitchTimes {
  ToTime: TTQ;
  @values(_enabled) ToEnabled: BI7;
  FromTime: TTQ;
  @values(_enabled) FromEnabled: BI7;
}

/**
 * Switch-time slot read and written, one slot per telegram, the checksum computed at run time
 * (`@wcrc` on the model): end time then start time, each with its enable flag.
 */
@inherit(crcr, crcw)
model SwitchTimesSetting {
  ToTime: TTQ;
  @values(_enabled) ToEnabled: BI7;
  FromTime: TTQ;
  @values(_enabled) FromEnabled: BI7;
}

/**
 * One switch-time slot with the start in the first byte, the reverse of SwitchTimes: the order of
 * the remote control WCM-FB. An empty slot is ff ff there (80 80 on the FS units); ebusd answers
 * it with "argument value out of valid range", TTQ having no code for it.
 */
model SwitchTimesStartFirst {
  FromTime: TTQ;
  @values(_enabled) FromEnabled: BI7;
  ToTime: TTQ;
  @values(_enabled) ToEnabled: BI7;
}

/** Switch-time slot written, as SwitchTimesSetting; its read side is SwitchTimes. */
@inherit(crcw)
model SwitchTimesWrite {
  ...SwitchTimes;
}

// --- weekly programs of the room units (FS), read side, see evidence ---
// Three switch-time slots per weekday. Register address: the weekday in the high nibble
// (1 = Monday to 7 = Sunday) and the slot in the low nibble (0 to 2); the second byte selects
// the program.

// heating program 1 (0x14)

/** heating program 1, Monday slot 1 */
@ext(0xa4, 0x10, 0x14)
model HCProgram1Mon1 is SwitchTimes;

/** heating program 1, Monday slot 2 */
@ext(0xf8, 0x11, 0x14)
model HCProgram1Mon2 is SwitchTimes;

/** heating program 1, Monday slot 3 */
@ext(0x1c, 0x12, 0x14)
model HCProgram1Mon3 is SwitchTimes;

/** heating program 1, Tuesday slot 1 */
@ext(0x28, 0x20, 0x14)
model HCProgram1Tue1 is SwitchTimes;

/** heating program 1, Tuesday slot 2 */
@ext(0x74, 0x21, 0x14)
model HCProgram1Tue2 is SwitchTimes;

/** heating program 1, Tuesday slot 3 */
@ext(0x90, 0x22, 0x14)
model HCProgram1Tue3 is SwitchTimes;

/** heating program 1, Wednesday slot 1 */
@ext(0x98, 0x30, 0x14)
model HCProgram1Wed1 is SwitchTimes;

/** heating program 1, Wednesday slot 2 */
@ext(0xc4, 0x31, 0x14)
model HCProgram1Wed2 is SwitchTimes;

/** heating program 1, Wednesday slot 3 */
@ext(0x20, 0x32, 0x14)
model HCProgram1Wed3 is SwitchTimes;

/** heating program 1, Thursday slot 1 */
@ext(0x6c, 0x40, 0x14)
model HCProgram1Thu1 is SwitchTimes;

/** heating program 1, Thursday slot 2 */
@ext(0x30, 0x41, 0x14)
model HCProgram1Thu2 is SwitchTimes;

/** heating program 1, Thursday slot 3 */
@ext(0xd4, 0x42, 0x14)
model HCProgram1Thu3 is SwitchTimes;

/** heating program 1, Friday slot 1 */
@ext(0xdc, 0x50, 0x14)
model HCProgram1Fri1 is SwitchTimes;

/** heating program 1, Friday slot 2 */
@ext(0x80, 0x51, 0x14)
model HCProgram1Fri2 is SwitchTimes;

/** heating program 1, Friday slot 3 */
@ext(0x64, 0x52, 0x14)
model HCProgram1Fri3 is SwitchTimes;

/** heating program 1, Saturday slot 1 */
@ext(0x50, 0x60, 0x14)
model HCProgram1Sat1 is SwitchTimes;

/** heating program 1, Saturday slot 2 */
@ext(0x0c, 0x61, 0x14)
model HCProgram1Sat2 is SwitchTimes;

/** heating program 1, Saturday slot 3 */
@ext(0xe8, 0x62, 0x14)
model HCProgram1Sat3 is SwitchTimes;

/** heating program 1, Sunday slot 1 */
@ext(0xe0, 0x70, 0x14)
model HCProgram1Sun1 is SwitchTimes;

/** heating program 1, Sunday slot 2 */
@ext(0xbc, 0x71, 0x14)
model HCProgram1Sun2 is SwitchTimes;

/** heating program 1, Sunday slot 3 */
@ext(0x58, 0x72, 0x14)
model HCProgram1Sun3 is SwitchTimes;

// heating program 2 (0x15)

/** heating program 2, Monday slot 1 */
@ext(0xa5, 0x10, 0x15)
model HCProgram2Mon1 is SwitchTimes;

/** heating program 2, Monday slot 2 */
@ext(0xf9, 0x11, 0x15)
model HCProgram2Mon2 is SwitchTimes;

/** heating program 2, Monday slot 3 */
@ext(0x1d, 0x12, 0x15)
model HCProgram2Mon3 is SwitchTimes;

/** heating program 2, Tuesday slot 1 */
@ext(0x29, 0x20, 0x15)
model HCProgram2Tue1 is SwitchTimes;

/** heating program 2, Tuesday slot 2 */
@ext(0x75, 0x21, 0x15)
model HCProgram2Tue2 is SwitchTimes;

/** heating program 2, Tuesday slot 3 */
@ext(0x91, 0x22, 0x15)
model HCProgram2Tue3 is SwitchTimes;

/** heating program 2, Wednesday slot 1 */
@ext(0x99, 0x30, 0x15)
model HCProgram2Wed1 is SwitchTimes;

/** heating program 2, Wednesday slot 2 */
@ext(0xc5, 0x31, 0x15)
model HCProgram2Wed2 is SwitchTimes;

/** heating program 2, Wednesday slot 3 */
@ext(0x21, 0x32, 0x15)
model HCProgram2Wed3 is SwitchTimes;

/** heating program 2, Thursday slot 1 */
@ext(0x6d, 0x40, 0x15)
model HCProgram2Thu1 is SwitchTimes;

/** heating program 2, Thursday slot 2 */
@ext(0x31, 0x41, 0x15)
model HCProgram2Thu2 is SwitchTimes;

/** heating program 2, Thursday slot 3 */
@ext(0xd5, 0x42, 0x15)
model HCProgram2Thu3 is SwitchTimes;

/** heating program 2, Friday slot 1 */
@ext(0xdd, 0x50, 0x15)
model HCProgram2Fri1 is SwitchTimes;

/** heating program 2, Friday slot 2 */
@ext(0x81, 0x51, 0x15)
model HCProgram2Fri2 is SwitchTimes;

/** heating program 2, Friday slot 3 */
@ext(0x65, 0x52, 0x15)
model HCProgram2Fri3 is SwitchTimes;

/** heating program 2, Saturday slot 1 */
@ext(0x51, 0x60, 0x15)
model HCProgram2Sat1 is SwitchTimes;

/** heating program 2, Saturday slot 2 */
@ext(0x0d, 0x61, 0x15)
model HCProgram2Sat2 is SwitchTimes;

/** heating program 2, Saturday slot 3 */
@ext(0xe9, 0x62, 0x15)
model HCProgram2Sat3 is SwitchTimes;

/** heating program 2, Sunday slot 1 */
@ext(0xe1, 0x70, 0x15)
model HCProgram2Sun1 is SwitchTimes;

/** heating program 2, Sunday slot 2 */
@ext(0xbd, 0x71, 0x15)
model HCProgram2Sun2 is SwitchTimes;

/** heating program 2, Sunday slot 3 */
@ext(0x59, 0x72, 0x15)
model HCProgram2Sun3 is SwitchTimes;

// heating program 3 (0x16)

/** heating program 3, Monday slot 1 */
@ext(0xa6, 0x10, 0x16)
model HCProgram3Mon1 is SwitchTimes;

/** heating program 3, Monday slot 2 */
@ext(0xfa, 0x11, 0x16)
model HCProgram3Mon2 is SwitchTimes;

/** heating program 3, Monday slot 3 */
@ext(0x1e, 0x12, 0x16)
model HCProgram3Mon3 is SwitchTimes;

/** heating program 3, Tuesday slot 1 */
@ext(0x2a, 0x20, 0x16)
model HCProgram3Tue1 is SwitchTimes;

/** heating program 3, Tuesday slot 2 */
@ext(0x76, 0x21, 0x16)
model HCProgram3Tue2 is SwitchTimes;

/** heating program 3, Tuesday slot 3 */
@ext(0x92, 0x22, 0x16)
model HCProgram3Tue3 is SwitchTimes;

/** heating program 3, Wednesday slot 1 */
@ext(0x9a, 0x30, 0x16)
model HCProgram3Wed1 is SwitchTimes;

/** heating program 3, Wednesday slot 2 */
@ext(0xc6, 0x31, 0x16)
model HCProgram3Wed2 is SwitchTimes;

/** heating program 3, Wednesday slot 3 */
@ext(0x22, 0x32, 0x16)
model HCProgram3Wed3 is SwitchTimes;

/** heating program 3, Thursday slot 1 */
@ext(0x6e, 0x40, 0x16)
model HCProgram3Thu1 is SwitchTimes;

/** heating program 3, Thursday slot 2 */
@ext(0x32, 0x41, 0x16)
model HCProgram3Thu2 is SwitchTimes;

/** heating program 3, Thursday slot 3 */
@ext(0xd6, 0x42, 0x16)
model HCProgram3Thu3 is SwitchTimes;

/** heating program 3, Friday slot 1 */
@ext(0xde, 0x50, 0x16)
model HCProgram3Fri1 is SwitchTimes;

/** heating program 3, Friday slot 2 */
@ext(0x82, 0x51, 0x16)
model HCProgram3Fri2 is SwitchTimes;

/** heating program 3, Friday slot 3 */
@ext(0x66, 0x52, 0x16)
model HCProgram3Fri3 is SwitchTimes;

/** heating program 3, Saturday slot 1 */
@ext(0x52, 0x60, 0x16)
model HCProgram3Sat1 is SwitchTimes;

/** heating program 3, Saturday slot 2 */
@ext(0x0e, 0x61, 0x16)
model HCProgram3Sat2 is SwitchTimes;

/** heating program 3, Saturday slot 3 */
@ext(0xea, 0x62, 0x16)
model HCProgram3Sat3 is SwitchTimes;

/** heating program 3, Sunday slot 1 */
@ext(0xe2, 0x70, 0x16)
model HCProgram3Sun1 is SwitchTimes;

/** heating program 3, Sunday slot 2 */
@ext(0xbe, 0x71, 0x16)
model HCProgram3Sun2 is SwitchTimes;

/** heating program 3, Sunday slot 3 */
@ext(0x5a, 0x72, 0x16)
model HCProgram3Sun3 is SwitchTimes;

// hot-water program (0x17)

/** hot-water program, Monday slot 1 */
@ext(0xa7, 0x10, 0x17)
model DHWProgramMon1 is SwitchTimes;

/** hot-water program, Monday slot 2 */
@ext(0xfb, 0x11, 0x17)
model DHWProgramMon2 is SwitchTimes;

/** hot-water program, Monday slot 3 */
@ext(0x1f, 0x12, 0x17)
model DHWProgramMon3 is SwitchTimes;

/** hot-water program, Tuesday slot 1 */
@ext(0x2b, 0x20, 0x17)
model DHWProgramTue1 is SwitchTimes;

/** hot-water program, Tuesday slot 2 */
@ext(0x77, 0x21, 0x17)
model DHWProgramTue2 is SwitchTimes;

/** hot-water program, Tuesday slot 3 */
@ext(0x93, 0x22, 0x17)
model DHWProgramTue3 is SwitchTimes;

/** hot-water program, Wednesday slot 1 */
@ext(0x9b, 0x30, 0x17)
model DHWProgramWed1 is SwitchTimes;

/** hot-water program, Wednesday slot 2 */
@ext(0xc7, 0x31, 0x17)
model DHWProgramWed2 is SwitchTimes;

/** hot-water program, Wednesday slot 3 */
@ext(0x23, 0x32, 0x17)
model DHWProgramWed3 is SwitchTimes;

/** hot-water program, Thursday slot 1 */
@ext(0x6f, 0x40, 0x17)
model DHWProgramThu1 is SwitchTimes;

/** hot-water program, Thursday slot 2 */
@ext(0x33, 0x41, 0x17)
model DHWProgramThu2 is SwitchTimes;

/** hot-water program, Thursday slot 3 */
@ext(0xd7, 0x42, 0x17)
model DHWProgramThu3 is SwitchTimes;

/** hot-water program, Friday slot 1 */
@ext(0xdf, 0x50, 0x17)
model DHWProgramFri1 is SwitchTimes;

/** hot-water program, Friday slot 2 */
@ext(0x83, 0x51, 0x17)
model DHWProgramFri2 is SwitchTimes;

/** hot-water program, Friday slot 3 */
@ext(0x67, 0x52, 0x17)
model DHWProgramFri3 is SwitchTimes;

/** hot-water program, Saturday slot 1 */
@ext(0x53, 0x60, 0x17)
model DHWProgramSat1 is SwitchTimes;

/** hot-water program, Saturday slot 2 */
@ext(0x0f, 0x61, 0x17)
model DHWProgramSat2 is SwitchTimes;

/** hot-water program, Saturday slot 3 */
@ext(0xeb, 0x62, 0x17)
model DHWProgramSat3 is SwitchTimes;

/** hot-water program, Sunday slot 1 */
@ext(0xe3, 0x70, 0x17)
model DHWProgramSun1 is SwitchTimes;

/** hot-water program, Sunday slot 2 */
@ext(0xbf, 0x71, 0x17)
model DHWProgramSun2 is SwitchTimes;

/** hot-water program, Sunday slot 3 */
@ext(0x5b, 0x72, 0x17)
model DHWProgramSun3 is SwitchTimes;

// circulation program (0x1a)

/** circulation program, Monday slot 1 */
@ext(0xaa, 0x10, 0x1a)
model CircProgramMon1 is SwitchTimes;

/** circulation program, Monday slot 2 */
@ext(0xf6, 0x11, 0x1a)
model CircProgramMon2 is SwitchTimes;

/** circulation program, Monday slot 3 */
@ext(0x12, 0x12, 0x1a)
model CircProgramMon3 is SwitchTimes;

/** circulation program, Tuesday slot 1 */
@ext(0x26, 0x20, 0x1a)
model CircProgramTue1 is SwitchTimes;

/** circulation program, Tuesday slot 2 */
@ext(0x7a, 0x21, 0x1a)
model CircProgramTue2 is SwitchTimes;

/** circulation program, Tuesday slot 3 */
@ext(0x9e, 0x22, 0x1a)
model CircProgramTue3 is SwitchTimes;

/** circulation program, Wednesday slot 1 */
@ext(0x96, 0x30, 0x1a)
model CircProgramWed1 is SwitchTimes;

/** circulation program, Wednesday slot 2 */
@ext(0xca, 0x31, 0x1a)
model CircProgramWed2 is SwitchTimes;

/** circulation program, Wednesday slot 3 */
@ext(0x2e, 0x32, 0x1a)
model CircProgramWed3 is SwitchTimes;

/** circulation program, Thursday slot 1 */
@ext(0x62, 0x40, 0x1a)
model CircProgramThu1 is SwitchTimes;

/** circulation program, Thursday slot 2 */
@ext(0x3e, 0x41, 0x1a)
model CircProgramThu2 is SwitchTimes;

/** circulation program, Thursday slot 3 */
@ext(0xda, 0x42, 0x1a)
model CircProgramThu3 is SwitchTimes;

/** circulation program, Friday slot 1 */
@ext(0xd2, 0x50, 0x1a)
model CircProgramFri1 is SwitchTimes;

/** circulation program, Friday slot 2 */
@ext(0x8e, 0x51, 0x1a)
model CircProgramFri2 is SwitchTimes;

/** circulation program, Friday slot 3 */
@ext(0x6a, 0x52, 0x1a)
model CircProgramFri3 is SwitchTimes;

/** circulation program, Saturday slot 1 */
@ext(0x5e, 0x60, 0x1a)
model CircProgramSat1 is SwitchTimes;

/** circulation program, Saturday slot 2 */
@ext(0x02, 0x61, 0x1a)
model CircProgramSat2 is SwitchTimes;

/** circulation program, Saturday slot 3 */
@ext(0xe6, 0x62, 0x1a)
model CircProgramSat3 is SwitchTimes;

/** circulation program, Sunday slot 1 */
@ext(0xee, 0x70, 0x1a)
model CircProgramSun1 is SwitchTimes;

/** circulation program, Sunday slot 2 */
@ext(0xb2, 0x71, 0x1a)
model CircProgramSun2 is SwitchTimes;

/** circulation program, Sunday slot 3 */
@ext(0x56, 0x72, 0x1a)
model CircProgramSun3 is SwitchTimes;

enum _onoff {
  off: 0,
  on: 1,
}

/** off or on */
@values(_onoff)
scalar onoff16 extends SIN;

enum _legionellaDay {
  off: 0,
  Monday: 1,
  Tuesday: 2,
  Wednesday: 3,
  Thursday: 4,
  Friday: 5,
  Saturday: 6,
  Sunday: 7,
}

/** day of the week, or off */
@values(_legionellaDay)
scalar legionellaDay extends SIN;

enum _circuitType {
  FloorBaseHeating: 0,
  FloorHeating: 1,
  Radiator60: 2,
  Radiator70: 3,
  Convector: 4,
  Universal: 5,
}

/** heating circuit type */
@values(_circuitType)
scalar circuitType extends SIN;

enum _operatingMode {
  Standby: 1,
  HeatingOperation: 3,
  SetbackOperation: 4,
  HolidaySummer: 5,
  HeatingProgram1: 11,
  HeatingProgram2: 12,
  HeatingProgram3: 13,

  // Not in the gateway manual's list for a room unit or a heating module (83272304, range 1 to
  // 13) and never read on this project's bus. Named from the vendor service tool, whose
  // system-manager form lists value 20 of register 274 as a standby of the boiler (WTC); its
  // room-unit forms carry no list. A third party names the same value "standbyWtc" on a heat-pump
  // room unit, software 8002, without bytes. For reads only: the
  // written list below does not hold it.
  BoilerStandby: 20,
}

/** operating mode of a heating circuit */
@values(_operatingMode)
scalar operatingMode extends SIN;

// The seven choices of the panel (83277704 p. 16).
enum _operatingModeWritten {
  Standby: 1,
  HeatingOperation: 3,
  SetbackOperation: 4,
  HolidaySummer: 5,
  HeatingProgram1: 11,
  HeatingProgram2: 12,
  HeatingProgram3: 13,
}

/** operating mode of a heating circuit */
@values(_operatingModeWritten)
scalar operatingModeWritten extends SIN;

// Settings of a heating circuit the vendor service tool reads with `09 02` on the room unit's
// screens (evidence ebusd-test-session-2026-12-18 of the workbench): each answers the same by
// `50 22`. Read only. A room unit answers 0x8000 for the circuit settings its module holds.

/** normal flow temperature setpoint (vendor form, register 297) */
@ext(0x39, 0x29, 0x01)
model NormalSupplyTemp is CrcRead<otemp10>;

/** setback flow temperature setpoint (vendor form, register 298) */
@ext(0xdd, 0x2a, 0x01)
model SetbackSupplyTemp is CrcRead<otemp10>;

enum _roomSensor {
  ExternalRoomSensor: 1,
  InternalRoomSensor: 2,
  SensorInBoiler: 4,
}

/** room temperature sensor of a room unit */
@values(_roomSensor)
scalar roomSensor extends SIN;

/** room temperature sensor the room unit uses (vendor form: configuration FS, register 16) */
@ext(0xb0, 0x10, 0x00)
model RoomSensorConfig is CrcRead<roomSensor>;

enum _pumpControl {
  Stepped: 0,
  PWM: 1,
}

/** control of a heating-circuit pump */
@values(_pumpControl)
scalar pumpControl extends SIN;

/** control of the heating-circuit pump (vendor form: pump, register 857) */
@ext(0xcf, 0x59, 0x03)
model PumpControl is CrcRead<pumpControl>;

enum _solarYieldHC {
  Off: 0,
  HeatingProgram3: 1,
  SupplyMax: 2,
}

/** use of a solar yield by a heating circuit */
@values(_solarYieldHC)
scalar solarYieldHC extends SIN;

/** use of a solar yield by the heating circuit (vendor form, register 1710) */
@ext(0x06, 0xae, 0x06)
model SolarYieldHC is CrcRead<solarYieldHC>;

enum _cascadeBoiler {
  A: 0,
  B: 1,
}

/** boiler of the cascade, by its letter */
@values(_cascadeBoiler)
scalar cascadeBoiler extends SIN;

enum _holidayLevel {
  Antifreeze: 0,
  Setback: 1,
}

/** temperature level during a holiday period */
@values(_holidayLevel)
scalar holidayLevel extends SIN;

/** temperature level of the reduced periods of a heating circuit (same list as the holiday level) */
@values(_holidayLevel)
scalar reducedOperation extends SIN;

enum _buildingConstruction {
  Heavy: 0,
  Light: 1,
}

/** building construction */
@values(_buildingConstruction)
scalar buildingConstruction extends SIN;

// Order of the values as the vendor service tool lists them; the manual of the room unit lists
// "room" before "outside and room".
enum _controlVariation {
  ConstantFlow: 0,
  Outside: 1,
  OutsideAndRoom: 2,
  Room: 3,
}

/** control variation of a heating circuit */
@values(_controlVariation)
scalar controlVariation extends SIN;

// Phases 0 to 8 as the WTC-GB manual (83251704 p. 44) and the vendor's gateway (83272304 p. 45)
// list them; the gateway gives fault codes from 11 in the same value (see evidence).
enum _operatingPhase {
  BurnerOff: 0x00,
  StandbyCheckFan: 0x01,
  PrepurgeSpeedAchieved: 0x02,
  Prepurge: 0x03,
  IgnitionSpeedAchieved: 0x04,
  Ignition: 0x05,
  BurnerInOperation: 0x06,
  GasValveCheck: 0x07,
  PostPurge: 0x08,

  // Phase 9 is forced ventilation on the oil boiler WTC-OB only (83314005 p. 45): the WTC-GB
  // lists 0 to 8 (83251704 p. 44), the WTC 15-A to 32-A uses 9 for its post-purge.
  ForcedVenting: 0x09,
}

/** burner operating phase */
@values(_operatingPhase)
scalar operatingPhase extends UCH;

/**
 * Boiler burner load (PBSB 05 04): current load and the configured minimum and maximum.
 * Incoming only, decoded passively.
 */
@ext(0x05, 0x04)
model Power {
  /** current burner load */
  CurrentLoad: percent0;

  /** minimum burner load */
  MinLoad: percent0;

  /** maximum burner load */
  MaxLoad: percent0;
}

// Signed sixteenths without the range of the shared template `temp`: the field carries what
// the sender computes, not a value checked against the range of a setpoint.
/** temperature */
@unit("°C")
scalar temp16 extends D2C;

/**
 * Command in the second byte of a heat demand (PBSB 05 07): 3 and 4 the circulation of the hot water, 5 and 6 heating. No
 * other number was seen in any telegram; 0xff is none.
 */
enum _powerDemandAction {
  CirculationOff: 0x03,
  CirculationOn: 0x04,
  HeatingOff: 0x05,
  HeatingOn: 0x06,
}

/**
 * Heat demand (PBSB 05 07), sent about every 20 s without an answer: by each room unit to the
 * cascade manager (ZZ 0xf1), and by the cascade manager to each boiler (ZZ 0x03, 0x13, the
 * master addresses of the boilers). Incoming only, decoded passively. Bytes whose meaning no
 * independent figure confirms are kept unnamed (see evidence).
 */
@ext(0x05, 0x07)
model PowerDemand {
  // From the cascade manager, over ten days of telegrams (2026-11-09 to 2026-11-19): 0x66 to
  // the first boiler and 0xee to the second exactly while the modulation demand is above 0,
  // 0x55 and 0x00 while it is 0. From the room units: 0xbb while the unit asks for heat, setback
  // included, and 0x55 within 15 s of the H1 input of the heating module closing, with the
  // function of H1 set to standby (the room setpoint then drops to the frost setpoint). The
  // vendor service tool, window "System heat control", shows 85 as "Release HC" unchecked and
  // 187 as checked, "Release DHW" checked in both: the byte carries the releases of heating
  // and hot water, not a standby as such. Which bit is which is not separated (no circuit seen
  // with the hot-water release off). A code, not a set of flags.
  /** request state: power requested (0x66, 0xee) or not (0x55, 0x00) from the cascade manager; heating released (0xbb) or not (0x55) from a room unit */
  Status: UCH;

  // The manager alternates two pairs. 5 / 6 follows the heating flag of HcMode of circuit 1, the
  // manager's direct circuit (address 50), in 99.97 % of 632 155 telegrams (March to July 2026).
  // 4 lasts 600 s, the manager's own circulation time of the legionella protection (parameter
  // 583), once a week right after that charge of the hot water; output MFA 2 (circulation pump
  // there) read on in both windows where it was read. Whether the manager also sends 4 with its daily
  // circulation program is not known. Evidence: outputs-and-faults-history.
  // A WCM-FB on a WTC 15-A without manager does (138 329 updates over 32 days, reported by its
  // owner): 4 during the three daily circulation windows and for 3 min after each of the four weekly
  // legionella charges, 3 the rest of the time. No circulation pump is fitted there: a request, not
  // the state of an output. Evidence: wtc15a-sw0306-third-party-reads.
  // A WCM-FS 96.22 on a WTC 25-A without manager sends 4 during the circulation run of a hot-water
  // push started on the unit, for the time set in P609 (180 s, then 299 s with 300 s set), and 3
  // before and after. So 4 alone does not say why the circulation is asked for. Evidence:
  // ww-push-room-unit.
  /** second byte: from the cascade manager two commands in turn, 5 / 6 heating of its direct circuit off / on, 3 / 4 circulation of the legionella protection off / on; a room unit sends 0xff, or without a cascade manager 3 / 4 circulation request off / on, for the circulation program, after a legionella charge and at the start of a hot-water push */
  @values(_powerDemandAction)
  Action: UCH;

  // From a room unit, the heat demand of its heating circuit. From the cascade manager, its
  // modulation limit temperature: system setpoint plus modulation differential plus the drop
  // across the plate exchanger (B24 minus B22).
  /** requested flow temperature */
  HeatDemandTemp: temp16;

  /** fifth and sixth byte, meaning not established */
  @maxLength(2)
  Ukn5: HEX;

  // Equal to the setpoint the boiler automat holds in RAM 0x6e. Not available from a room unit.
  // From the cascade manager to a boiler this is what the boiler display shows as info value i13
  // (62 and 58 on the display, 62.0 and 58.0 here, on a boiler firing in cascade, 2026-11-29), so
  // i13 needs no message of its own. A boiler without demand shows 8 (its low setpoint) there
  // while this field reads 0.0: the display equals the field only while the boiler is driven.
  /** modulation demand */
  Modulation: percent1;

  // From the cascade manager, equal to the setpoint the boiler automat holds in RAM 0x6f. A room
  // unit behind a cascade manager sends 0xff. Without one, a unit that handles the hot water sends
  // its setpoint in force: on a WCM-FS 96.22, 40.0 (reduced) went to 50.0 (normal) for 880 s with a
  // hot-water push, whatever P609. Evidence: ww-push-room-unit.
  /** domestic hot water setpoint */
  DHWSetTemp: temp1;

  /** ninth byte, meaning not established */
  Ukn9: UCH;
}

/**
 * Boiler status the WTC broadcasts (PBSB 50 0A). Incoming only: the boiler sends it on its
 * own, so ebusd decodes it passively. Field layout confirmed against a live broadcast frame
 * (see evidence).
 */
@ext(0x50, 0x0a)
model Status {
  /** status byte */
  Status1: UCH;

  // Phases 7 to 9 differ on the WTC-A series: the manual of the WTC 15-A to 32-A (83053005
  // p. 41) lists 7 and 8 as the checks of gas valves V1 and V2 and 9 as the post-purge. On a
  // WTC 45-A (automat software 12.00) phase 8 was seen once, after the flame and both gas
  // valves went off and 30 s before phase 0, and the owner of that boiler names it the check of
  // gas valve V2: third-party data, no bus read of this project. The names of the value list
  // stay those of the WTC-GB. Evidence: broadcast-kastatus, wtc45a-third-party-data.
  // Fault numbers: a boiler with F36 sent 36 while register 1 of the manager and of the room
  // units read 36. A fault of the manager itself (181) sets the error bit of the broadcast and
  // leaves the phase alone. Evidence: outputs-and-faults-history.
  /** burner operating phase; on a WTC-A boiler (WTC 15-A to 32-A, vendor manual) 7 and 8 are the checks of gas valves V1 and V2 and 9 the post-purge; while the error bit is set, the number of the fault or warning (36, 57 and 80 seen) */
  OperatingPhase: operatingPhase;

  Ukn2_1: BI0;
  Ukn2_2: BI1;
  Ukn2_3: BI2;
  @values(_onoff) Flame: BI3;
  @values(_onoff) GasValve1: BI4;
  @values(_onoff) GasValve2: BI5;
  @values(_onoff) Pump: BI6;
  @values(_onoff) Error: BI7;
  @values(_onoff) ManualStartUp: BI0;

  // PowerRequestTaken and PowerRequested follow the power request on a WTC-GB under a cascade manager:
  // over ten days (2026-11-09 to 11-19, 647 starts and 648 stops of two boilers) both equal the
  // power request of the manager's heat demand (PowerDemand status 0x66 / 0xee) in all but 24 of
  // 57 119 status telegrams, 22 of those sent within a second of a change. Both are on with the
  // burner off before a start and off while the boiler still fires after the request is
  // withdrawn and in post-purge; read against the fan speed over one start and one stop, the
  // second bit is off in the post-purge telegram. What each bit is exactly is not established;
  // PowerRequested turns just before PowerRequestTaken. Evidence: boiler-status-demand-bits.
  /** on while the boiler has a power request of the cascade manager, from the request to its end, whatever the burner does; turns a moment after PowerRequested; on a single boiler without manager what it follows is not established */
  @values(_onoff) PowerRequestTaken: BI1;

  Ukn3_3: BI2;
  @values(_onoff) Service: BI3;
  Ukn3_5: BI4;

  /** on while the boiler has a power request of the cascade manager, from the request to its end, whatever the burner and the fan do */
  @values(_onoff) PowerRequested: BI5;

  // On the WTC-GB this bit equals Pump in every telegram (boiler-status-demand-bits). On a single
  // gas boiler WTC 45-A (357 broadcasts, wtc45a-third-party-data) it is on exactly in phase 6
  // while Pump is on throughout, and on a WTC 25-A (second-installation-ebus2mqtt) it is on with
  // the burner: there it is no circulation pump. On both, PowerRequestTaken was on in every
  // telegram, burner off included; on a third single gas boiler, a WTC 25-A, it is off in the one
  // telegram posted, with burner and pump off (wtc25a-sw0315-third-party-reads), so it is not on
  // in every telegram of these boilers and what it follows there is not established. Third-party
  // data, no bus read of this project; the name is kept.
  /** on a WTC-GB equal to Pump; on a single gas boiler WTC 25-A or 45-A on while the burner fires, not a circulation pump (seen on two other installations) */
  @values(_onoff) CircPump: BI6;

  // The last status bit is the hot-water load: on 2026-11-29 it went from off to on in the second
  // the one-time load ("Push ECS") was started on the cascade manager's display, with the set
  // temperature of this broadcast rising from 44 to 66 and, three seconds later, the hot-water
  // setpoint of the manager's heat demand (PowerDemand) to the boilers from 8.0 to 50.0. Whether
  // the bit is the pump itself or the load request that starts it is not separated.
  @values(_onoff) DHWPump: BI7;

  /** burner load */
  Load: percent0;

  /** boiler flow temperature */
  SupplyTemp: temp1;

  // Byte 6 was named flue gas temperature and read in whole degrees up to 3.0.2. Boilers whose
  // flue gas sensor works send 0xff here on five series, firing included (on the test site the
  // info value i31 read 49 while this byte read 0xff, and 142 657 status telegrams of ten days
  // all read 0xff). Where a value comes, it fits half degrees: on a WTC 25-A with a solar tank
  // 0x60 was the panel's "Calorifer 48.0", and three other installations with a value send
  // 28.0 to 60.0, at or below the flow temperature. The WTC 15-A to 32-A has optional buffer
  // sensors B10 and B11 (info values I38 and I39, vendor manual 83053005 p. 40); which one this
  // is, is not established. Evidence: boiler-status-byte6.
  /** storage tank temperature; which sensor it is (buffer B10 or B11 on a WTC-A) is not established; not available without one */
  StorageTemp: temp1;

  /** domestic hot water temperature */
  DHWTemp: temp1;

  /** outside temperature */
  OutsideTemp: temp2;

  /** outside temperature, weighted over time */
  OutsideWeightedTemp: temp2;

  /** boiler flow setpoint */
  SupplySetTemp: temp0;
}

// --- Gas boiler WTC 15-A to 45-A (WTC-A series), used by 08.w.ga12.SW1200 and 08.w.ga315.SW0315 ---

// Phases of info value i10 of the WTC-A series, as the two later manuals list them (83247504 p. 52,
// 09/2013, WTC 15-A and 25-A compact; 83240704 p. 44, 08/2020, WTC 45-A and 60-A): 7 the check of the
// gas valve relays, 8 the post-purge, no 9. The manual of 07/2005 (83053005 p. 41) has 7 and 8 for the
// two gas valves and 9 for the post-purge. Every phase 8 on record, on 12.00 and 03.15, comes
// right after phase 6 with the flame and both valves off, and phase 0 follows: a post-purge. Phase 7 was
// seen on a 03.15, three times, at a burner start, valves on and flame off. None was compared with the panel.
// Where the term is the one of the WTC-GB list (_operatingPhase) or of the oil automat
// (_oilOperatingPhase), the name is the same. The status broadcast of these boilers also carries
// phases above 8 that no manual names (12 to 14, 19): ebusd prints the number. Evidence:
// broadcast-kastatus, wtc45a-third-party-data.
enum _gasAOperatingPhase {
  BurnerOff: 0x00,
  StandbyCheckFan: 0x01,
  PrepurgeSpeedAchieved: 0x02,
  Prepurge: 0x03,
  IgnitionSpeedAchieved: 0x04,
  SafetyTime: 0x05,
  BurnerInOperation: 0x06,
  GasValveCheck: 0x07,
  PostPurge: 0x08,
}

/**
 * Status a single gas boiler of the WTC-A series broadcasts every 30 s (50 0A to 0xfe from
 * 0xf1). The layout of Status; the meaning of the bytes on these boilers, from three
 * installations without a system manager (third-party data). Bits not named here were either
 * never seen set or not seen to follow anything.
 */
model GasAStatus {
  /** status byte */
  Status1: UCH;

  // On a WTC 45-A (software 12.00) phases 0, 6 and 8 were seen in three hours, 8 once, after
  // the flame and both gas valves went off and 30 s before phase 0; on a WTC 25-A (software
  // 03.15) also 19, while the burner was starting.
  // Fault numbers: a WTC-GB sends the number of a fault here while its Error bit is set. So did a
  // 03.15 whose outside sensor was unplugged: 33, with Error below set, and clear without the fault. The burner was firing: the phase does not say so then.
  // A 04.10 sent 13, 14 and 16 with the bit clear, so a phase above 9 is a fault number only while
  // it is set. Evidence: broadcast-kastatus.
  /** operating phase (info value i10) */
  @values(_gasAOperatingPhase)
  OperatingPhase: UCH;

  Ukn2_1: BI0;
  Ukn2_2: BI1;
  Ukn2_3: BI2;
  @values(_onoff) Flame: BI3;
  @values(_onoff) GasValve1: BI4;
  @values(_onoff) GasValve2: BI5;
  @values(_onoff) Pump: BI6;

  // Set with a fault number in OperatingPhase (above): seen with 33 on a 03.15, clear without the fault, and
  // never set in the raw telegrams of boilers without a fault. The same bit as Error of a WTC-GB.
  /** a fault or warning is pending; the phase then holds its number */
  @values(_onoff)
  Error: BI7;

  Ukn3_1: BI0;

  // Bit 02. Single boilers without a system manager: set in all 357 broadcasts of a WTC 45-A
  // (12.00) and in the three of a WTC 25-A (03.15), burner off included; on a WTC 15-A (03.15)
  // set in 9 of 11 and clear in the two received about 1.5 min after a restart of its room unit;
  // clear in the one broadcast of a second WTC 25-A (03.15), burner and pump off. On a WTC-GB
  // under a system manager the same bit is PowerRequestTaken and follows the manager's demand.
  // Meaning here not established: not named. Evidence: wtc45a-third-party-data,
  // second-installation-ebus2mqtt (T1 to T3), wtc15a-sw0315-third-party-data (section 1),
  // wtc25a-sw0315-third-party-reads, boiler-status-demand-bits.
  Ukn3_2: BI1;

  Ukn3_3: BI2;
  Ukn3_4: BI3;

  // Bit 10. Over the raw broadcasts on record of boilers 12.00 and 03.15 it is set at 4 degrees outside and below
  // and clear at 5 and above; on a boiler whose P23 is known to be 5 that is the limit, and on one with P23 = 1 it is
  // clear at 3. The manual of the vendor's eBUS / Modbus gateway names the same bit frost protection (83272304 p. 45).
  // Evidence: gas-a-status-bits, wtc15a-sw1200-raw-states-2026-12-29.
  /** frost protection of the installation active: the outside temperature is below the limit P23 */
  @values(_onoff)
  FrostProtection: BI4;

  // Bit 20. Never set on a single boiler: none of the 357 broadcasts of the WTC 45-A, none of the
  // 11 received from three automats 03.15 (and the 4 one owner reconstructed), burner firing
  // included. On a WTC-GB it is PowerRequested and follows a cascade manager's request, so it
  // may need a manager to be set. Not named. Evidence: as for bit 02.
  Ukn3_6: BI5;

  // The bit CircPump of Status. On a WTC 45-A it is on in exactly the 184 of 357 broadcasts
  // that show phase 6, while Pump is on throughout; on a WTC 25-A it is on in the one broadcast
  // that shows phase 6 and off while the burner starts (phase 19) and is off. On another WTC 25-A
  // (03.15) it was on in phase 2 already, before the flame, and off in phase 8. On a WTC 15-A
  // (12.00) it is off with the flame on for hot water and on with the burner on for heating, twice
  // before the flame; and on a WTC 15-A (03.15) it was off with the flame on, most likely for hot water too.
  // On a WTC-60 (12.00) it was on from the start of a heating run and off in the next broadcast
  // with the flame still on, when the setpoint went from 62 to 90.
  // In four hours of raw broadcasts of a WTC 25-A (03.15) it was off in all 48 with the flame on
  // during a hot-water charge, and on from the start of each heating run. So "for heating" holds
  // for both; that it comes before the flame is seen on both too.
  // Evidence: wtc15a-sw1200-third-party-reads, wtc15a-sw1200-raw-states-2026-12-29, wtc60-sw1200-third-party-log,
  // wtc25a-sw0315-hot-water-cycle-2026-12-27.
  /** the burner is requested for heating: on from the start of a heating run, before the flame; off for hot water */
  @values(_onoff)
  BurnerHeating: BI6;

  // Bit 80. On with the hot-water command of the changeover valve (RAM 0x28 bit 08) in every pass of two logs but those at a
  // change, a few minutes longer than the burner. The gateway manual gives bits 40 and 80 as the mode: 01 heating, 10 hot
  // water, 11 hot water with the pump in parallel (83272304 p. 45). Evidence: gas-a-status-bits.
  /** the boiler is in hot-water operation, with the burner on or off */
  @values(_onoff)
  DHWOperation: BI7;

  /** burner load */
  Load: percent0;

  /** boiler flow temperature */
  SupplyTemp: temp1;

  // Byte 6 as in Status: the storage tank temperature in half degrees. It is 0xff on the WTC 45-A
  // and on one WTC 25-A, and 0x60 on the WTC 25-A whose panel showed "Calorifer 48.0" at the same
  // time. On a WTC-60 with a hydraulic separator it is the sensor B11, i39 on the panel; open on a
  // boiler that has B10 too. Evidence: boiler-status-byte6.
  /** storage tank temperature; which sensor it is (buffer B10 or B11 on a WTC-A) is not established; not available without one */
  StorageTemp: temp1;

  /** domestic hot water temperature */
  DHWTemp: temp1;

  /** outside temperature */
  OutsideTemp: temp2;

  /** outside temperature, weighted over time */
  OutsideWeightedTemp: temp2;

  /** boiler flow setpoint */
  SupplySetTemp: temp0;
}

/**
 * Display slot read of a boiler automat of the WTC-A series (PB SB 50 03): the master sends one
 * data byte, the slot number (the parameter number for P15 and above, 0x80 plus the number for
 * an info value), so the request reads NN 01 and the slot. The automat answers six bytes for a
 * parameter: a type byte, the value, and four bytes that hold slot numbers and the lower bound
 * of the parameter. No check byte.
 */
@base(MF, 0x03)
model slotr {}

/** temperature difference */
@unit("K")
scalar temp0sk extends SCH;

/** temperature difference */
@unit("K")
scalar temp1k extends D1C;

// Signed with a fraction byte, without the range of temp2: a heating module that has no
// outside sensor answers -100.0, and ebusd rejects a whole message for one value out of range.
/** temperature */
@unit("°C")
scalar otemp2 extends D2B;

// The flow setpoint a room unit sends to its heating module: whole degrees first, then the
// fraction in 1/256, a D2B in big-endian order.
/** temperature */
@unit("°C")
@divisor(256)
scalar temp2r extends SIR;

// The room temperature a room unit sends to its heating module: signed whole degrees, -100
// when it sends none.
/** temperature */
@unit("°C")
scalar rtemp0s extends SCH;

/**
 * Exchange between a room controller and its heating module (PBSB 50 14). Incoming only:
 * the room controller sends the first part, the module answers with the second; ebusd decodes
 * both passively. Field layout confirmed against a live frame (see evidence); the room
 * controller's part is a flag byte, a byte not interpreted, the flow setpoint in whole degrees
 * and 1/256, the room temperature in whole degrees, a flag byte and a byte not interpreted. The
 * bits whose meaning is not established are named Ukn<byte>_<bit>: bytes 1 and 2 are the two
 * flag bytes the room controller sends, byte 3 the flag byte of the answer that holds Pump and
 * the valves.
 */
@ext(0x50, 0x14)
model HcMode {
  @out Ukn1_1: BI0;
  @out @values(_onoff) Heating: BI1;
  @out Ukn1_3: BI2;
  @out Ukn1_4: BI3;

  // Set during the comfort times of a WCM-FS's time program, by one frame and its owner's
  // reading (WTC 15-A installation): a candidate for a comfort period, not established.
  @out Ukn1_5: BI4;

  @out Ukn1_6: BI5;
  @out Ukn1_7: BI6;
  @out Ukn1_8: BI7;
  @out @maxLength(1) ign1: IGN;

  /** requested flow setpoint */
  @out SupplyHCSetTemp: temp2r;

  // Truncated, not rounded: 17.8, 17.6, 15.9 and 16.7 in the room unit's register were sent as
  // 17, 17, 15 and 16 (WTC 15-A installation, 20 raw frames).
  /** room temperature in whole degrees, -100 when the room unit sends none */
  @out RoomTemp: rtemp0s;

  @out Ukn2_1: BI0;
  @out Ukn2_2: BI1;
  @out Ukn2_3: BI2;
  @out @values(_onoff) DHW: BI3;
  @out Ukn2_5: BI4;
  @out Ukn2_6: BI5;
  @out Ukn2_7: BI6;
  @out Ukn2_8: BI7;

  // From a WCM-FS without a system manager (nothing answers at 50): twice the hot-water
  // setpoint in force, 5a by day and 3c at night for 45 and 30 °C, switching at the edges of its
  // time program. The room unit of a WTC-60 sent its module 64 (50 °C), the byte its own heat
  // demand carries as hot-water setpoint, and the unit of another circuit ff in both. On the test
  // installation it is ff. Evidence: hcmode-layout.
  /** domestic hot water setpoint in force; not available from a room unit that does not handle the hot water */
  @out DHWSetTemp: temp1;

  // Boiler 1 with warning or fault 57: the answer of the manager (em1) held 57, those of the
  // two heating modules 0. Evidence: em-hcmode.
  /** operating mode; in the answer of the system manager, the number of a boiler's fault or warning while it is pending (57 seen) */
  @in Opmode: UCH;

  @in @values(_onoff) Pump: BI0;
  @in @values(_onoff) ValveClosing: BI1;
  @in @values(_onoff) ValveOpening: BI2;
  @in Ukn3_4: BI3;
  @in Ukn3_5: BI4;
  @in Ukn3_6: BI5;
  @in Ukn3_7: BI6;

  /** actual flow temperature */
  @in SupplyHCTemp: temp2;

  /** outside temperature, -100.0 when the module has no outside sensor */
  @in OutsideTemp: otemp2;

  /** boiler boost offset */
  @in BoilerMCBoostTemp: temp1k;

  /** maximum flow temperature */
  @in SupplyHCMaxTemp: temp1;

  /** minimum flow temperature */
  @in SupplyHCMinTemp: temp1;
}

// The reference the vendor tool takes for the hours since the last service of the WTC-GB: burner
// hours minus this value (evidence bc-burner-hours-at-service). High byte first.
/** burner hours at the last service, EEPROM 0x305 to 0x306 */
@inherit(memr)
@ext(0xa5, 0x06, 0x03, 0x12, 0x05)
model BurnerHoursAtService {
  @unit("h")
  value: UIR;
}

// The setpoint a cascade manager sends in the last byte of its heat demand (PowerDemand DHWSetTemp), as the automat
// holds it: 50 with 50.0 in the telegram in 102 of 102 pairs on two boilers, 8 with 8.0 on another day. Read together
// with RAM 0x6e (request 93 01 6e 01 6f) and with RAM 0x71, never alone, hence no example. Evidence: heat-demand.
/** hot-water setpoint in force of the boiler automat, RAM 0x6f */
@inherit(memr)
@ext(0x33, 0x01, 0x6f)
model BcAutomatDHWSetpoint {
  /** hot-water setpoint in force */
  @unit("°C")
  Value: SCH;
}

/** solar recovery during the legionella protection, register 5105 */
@ext(0x4b, 0xf1, 0x13)
model LegionellaSolar is CrcRead<onoff16>;

/** circulation pump during the legionella protection of a room unit, register 5107 */
@ext(0xf3, 0xf3, 0x13)
model UnitCircWithLegionella is CrcRead<onoff16>;

// End-user settings of the WTC-A automats. The vendor tool asks for the block with this very request, shows the fields and writes them in the same coding
// (evidence wtc-a-user-settings-simulated-2026-12-26). A field, or the summer/winter flag, that the tool was not seen sending for a software
// stays out of the public message of that software. The 02.16 has answered the request (evidence wtc15a-sw0216-forum-reads).
/** end-user settings of the boiler automat, EEPROM 0x3d to 0x43 */
@inherit(memr)
@ext(0xc1, 0x62, 0x3d)
model GaUserSettings {
  /** flow setpoint, normal operation */
  SupplySetpointNormal: temp0;

  /** flow setpoint, setback operation */
  SupplySetpointSetback: temp0;

  /** summer/winter changeover temperature */
  @unit("°C")
  SummerWinterTemp: BI0_5;

  /** top bit of the summer/winter byte: 0 winter operation, 1 summer operation */
  SummerWinterFlag: BI7;

  /** hot-water setpoint of the automat */
  DHWSetpoint: temp0;

  /** room setpoint, normal operation */
  RoomSetpointNormal: temp0;

  /** room setpoint, setback operation */
  RoomSetpointSetback: temp0;

  ign1: IGN;
}

/** end-user settings of the boiler itself, EEPROM 0x3d to 0x43: with a remote control connected, for emergency operation only */
@inherit(memr)
@ext(0xc1, 0x62, 0x3d)
model Ga315UserSettings {
  @maxLength(2)
  ign2: IGN;

  /** summer/winter changeover temperature */
  @unit("°C")
  SummerWinterTemp: BI0_5;

  /** hot-water setpoint of the automat */
  DHWSetpoint: temp0;

  /** room setpoint, normal operation */
  RoomSetpointNormal: temp0;

  /** room setpoint, setback operation */
  RoomSetpointSetback: temp0;

  ign1: IGN;
}

/** end-user settings of the boiler automat, EEPROM 0x3d to 0x43 */
@inherit(memr)
@ext(0xc1, 0x62, 0x3d)
model Ga12UserSettings {
  /** flow setpoint, normal operation */
  SupplySetpointNormal: temp0;

  /** flow setpoint, setback operation */
  SupplySetpointSetback: temp0;

  /** summer/winter changeover temperature */
  @unit("°C")
  SummerWinterTemp: BI0_5;

  @maxLength(1)
  ign2: IGN;

  /** room setpoint, normal operation */
  RoomSetpointNormal: temp0;

  /** room setpoint, setback operation */
  RoomSetpointSetback: temp0;

  ign1: IGN;
}
