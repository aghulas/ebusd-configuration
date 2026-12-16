import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";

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

// Parameter "DHW operation" of the vendor. Only 0 (Priority) has been read on the bus: the
// values of Sliding and Parallel are not established.
/** hot water loading with priority over the heating circuit, in parallel with it, or sliding */
@values(_DHWOperation)
scalar DHWOperation extends UIN;

// The register-read template (crcr / CrcRead) and otemp10 are shared from wtc_inc.tsp.

@zz(0x15) // system manager (KA)
namespace ka {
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
  model Boiler1Status is Wolf.Status;

  /** burner load of the first boiler */
  @inherit(up1)
  model Boiler1Power is Power;

  /** status of the second boiler */
  @inherit(up2)
  model Boiler2Status is Wolf.Status;

  /** burner load of the second boiler */
  @inherit(up2)
  model Boiler2Power is Power;

  /** error status, 0 when no error is pending */
  @ext(0x5c, 0x01, 0x00)
  model ErrorStatus is CrcRead<UIN>;

  /** heat demand of the heating circuit */
  @ext(0xb8, 0x02, 0x00)
  model HeatDemandTemp is CrcRead<temp10>;

  /** domestic hot water setpoint */
  @ext(0xe4, 0x03, 0x00)
  model DHWSetValue is CrcRead<otemp10>;

  /** outside sensor B1 */
  @ext(0x74, 0x0c, 0x00)
  model OutsideTemp is CrcRead<otemp10>;

  /** de-couple sensor B22 (hydraulic separator or plate exchanger, secondary side) */
  @ext(0x28, 0x0d, 0x00)
  model DeCoupleTemp is CrcRead<otemp10>;

  /** domestic hot water sensor B3 */
  @ext(0xcc, 0x0e, 0x00)
  model DHWTemp is CrcRead<otemp10>;

  /** configuration status */
  @ext(0xb0, 0x10, 0x00)
  model ConfigStatus is CrcRead<UIN>;

  /** outside temperature, weighted over time */
  @ext(0x7e, 0x0c, 0x0a)
  model OutsideWeightedTemp is CrcRead<otemp10>;

  /** firmware version, major part */
  @ext(0x45, 0x99, 0x01)
  model VersionMajor is CrcRead<UIN>;

  /** firmware version, minor part */
  @ext(0xa1, 0x9a, 0x01)
  model VersionMinor is CrcRead<UIN>;

  // Heating-circuit and hot-water settings, read side only (writes are a separate lot).

  /** normal room temperature setpoint */
  @ext(0x70, 0x05, 0x00)
  model RoomNormalTemp is CrcRead<temp10>;

  /** setback room temperature setpoint */
  @ext(0x58, 0x08, 0x00)
  model RoomSetbackTemp is CrcRead<temp10>;

  /** priority of the hot water loading over the heating circuit */
  @ext(0xd8, 0x23, 0x00)
  model DHWLoadingPriority is CrcRead<DHWOperation>;

  /** current burner modulation */
  @ext(0x48, 0x2c, 0x00)
  model ModulationStatus is CrcRead<percent>;

  // Read 10.0. A lead, one source: the KA manual's parameter 576 "hot water boost", the boiler
  // flow temperature above the hot-water setpoint while loading, 10.0 to 30.0 K (83258404 p. 98).
  /** hot water excess over its setpoint, as a temperature difference; which parameter it is is not established */
  @ext(0x14, 0x2d, 0x00)
  model DHWExcessTemp is CrcRead<excess10>;

  // Settings, read and written. The system manager acknowledges a write from any master but
  // takes the value only from source address 0xff (`write -s ff`).

  /** blocking time before a further boiler of the cascade is switched on */
  @wcrc(0x25, 0x00)
  @inherit(crcr, crcw)
  model BlockingTime {
    @minValue(0)
    @maxValue(30)
    value: minutes;
  }

  /** running time after which the boiler sequence of the cascade changes over */
  @wcrc(0xec, 0xfd)
  @inherit(crcr, crcw)
  model ChangeOverTime {
    @minValue(0)
    @maxValue(250)
    value: hours;
  }

  /** minimum temperature at the de-couple sensor */
  @wcrc(0xe7, 0xfd)
  @inherit(crcr, crcw)
  model DeCoupleMinTemp {
    @minValue(0)
    @maxValue(50)
    @step(0.5)
    value: temp10;
  }

  // Range 8.0 to 78.0 from the manual (83258404 p. 92). A write of 78.5 is acknowledged and not
  // taken; 77.5 is taken.
  /** de-couple maximum temperature (parameter 553) */
  @wcrc(0xe6, 0xfd)
  @inherit(crcr, crcw)
  model DeCoupleMaxTemp {
    @minValue(8)
    @maxValue(78)
    @step(0.5)
    value: temp10;
  }

  /** maximum flow temperature limit */
  @wcrc(0x28, 0x00)
  @inherit(crcr, crcw)
  model SupplyMaxTemp {
    @minValue(8)
    @maxValue(82)
    @step(0.5)
    value: temp10;
  }

  /** configured hot water setpoint */
  @wcrc(0x13, 0x00)
  @inherit(crcr, crcw)
  model DHWSetpoint {
    @minValue(40)
    @maxValue(60)
    @step(0.5)
    value: temp10;
  }

  /** day of the legionella protection */
  @wcrc(0x01, 0x01)
  @inherit(crcr, crcw)
  model DHWLegionellaDay {
    value: legionellaDay;
  }

  /** circulation pump during the legionella protection */
  @wcrc(0xf3, 0x13)
  @inherit(crcr, crcw)
  model CircWithLegionella {
    value: onoff16;
  }

  /** switching differential of the calorifier */
  @wcrc(0xe2, 0xfd)
  @inherit(crcr, crcw)
  model CalorifierSwitchDiff {
    @minValue(1)
    @maxValue(20)
    @step(0.5)
    value: diff10;
  }

  /** hot water switching differential, below the setpoint */
  @wcrc(0x40, 0x01)
  @inherit(crcr, crcw)
  model DHWSwitchDiff {
    @minValue(-10)
    @maxValue(-1)
    @step(0.5)
    value: diff10;
  }

  /** maximum hot water loading time */
  @wcrc(0x80, 0x01)
  @inherit(crcr, crcw)
  model DHWLoadTime {
    @minValue(0)
    @maxValue(180)
    @step(10)
    value: minutes;
  }

  /** hot water setpoint of the legionella protection */
  @wcrc(0x87, 0x05)
  @inherit(crcr, crcw)
  model LegionellaSetpoint {
    @minValue(40)
    @maxValue(80)
    @step(0.5)
    value: temp10;
  }

  /** running time of the circulation pump during legionella protection */
  @wcrc(0xb1, 0x09)
  @inherit(crcr, crcw)
  model LegionellaCirculationTime {
    @minValue(180)
    @maxValue(1200)
    @step(60)
    value: seconds;
  }

  /** factor 1/P of the power controller of the cascade */
  @wcrc(0x9f, 0x02)
  @inherit(crcr, crcw)
  model RegulationP {
    @minValue(10)
    @maxValue(300)
    value: UIN;
  }

  /** factor I of the power controller of the cascade */
  @wcrc(0x9e, 0x02)
  @inherit(crcr, crcw)
  model RegulationI {
    @minValue(10)
    @maxValue(200)
    value: UIN;
  }

  // Limits of the optimal operating range of the cascade (vendor parameters 535 and 536), in
  // percent of burner load: the manual gives 30 % to the maximum for the lower limit and the
  // minimum to 100 % for the upper one, so each bound depends on the other register.

  /** upper limit of the optimal operating range of the cascade */
  @wcrc(0xea, 0xfd)
  @inherit(crcr, crcw)
  model ModulationMax {
    @minValue(30)
    @maxValue(100)
    value: percent;
  }

  /** lower limit of the optimal operating range of the cascade */
  @wcrc(0xeb, 0xfd)
  @inherit(crcr, crcw)
  model ModulationMin {
    @minValue(30)
    @maxValue(100)
    value: percent;
  }

  // Read only, established by the register survey of 2026-11-19 and the vendor service tool's
  // screens (see evidence): settings of the cascade and of the hot water, and the primary
  // sensor of the plate exchanger.

  /** modulation differential added to the system setpoint for the modulation limit (parameter 538) */
  @ext(0x4d, 0xe9, 0xfd)
  model ModulationDiffTemp is CrcRead<diff10>;

  /** de-couple excess over the system setpoint (parameter 551) */
  @ext(0x11, 0xe8, 0xfd)
  model DeCoupleExcessTemp is CrcRead<diff10>;

  // The calorifier of the cascade is the buffer storage ("stock tampon", menu "Tampon" of the
  // manual, parameter 561, 0.0 to 10.0 K), not the hot-water cylinder.
  /** calorifier (buffer storage) excess, to make up for the losses of the pipes (parameter 561) */
  @ext(0xad, 0xe3, 0xfd)
  model CalorifierExcessTemp is CrcRead<diff10>;

  /** day of the start of summer time (parameter 593) */
  @ext(0x09, 0xde, 0xfd)
  model SummerTimeStartDay is CrcRead<UIN>;

  /** month of the start of summer time (parameter 593) */
  @ext(0x55, 0xdf, 0xfd)
  model SummerTimeStartMonth is CrcRead<month>;

  /** day of the end of summer time (parameter 594) */
  @ext(0x49, 0xe0, 0xfd)
  model SummerTimeEndDay is CrcRead<UIN>;

  /** month of the end of summer time (parameter 594) */
  @ext(0x15, 0xe1, 0xfd)
  model SummerTimeEndMonth is CrcRead<month>;

  // Boiler sequences of the cascade (parameters 533, 534), read only: each position holds the
  // boiler that comes first or second in that sequence.

  /** boiler sequence 1, first position */
  @ext(0x95, 0xca, 0xfd)
  model BoilerSequence1First is CrcRead<cascadeBoiler>;

  /** boiler sequence 1, second position */
  @ext(0xc9, 0xcb, 0xfd)
  model BoilerSequence1Second is CrcRead<cascadeBoiler>;

  /** boiler sequence 2, first position */
  @ext(0xe9, 0xd4, 0xfd)
  model BoilerSequence2First is CrcRead<cascadeBoiler>;

  /** boiler sequence 2, second position */
  @ext(0xb5, 0xd5, 0xfd)
  model BoilerSequence2Second is CrcRead<cascadeBoiler>;

  /** reduced hot-water setpoint (parameter 573) */
  @ext(0x12, 0x8a, 0x02)
  model DHWSetbackTemp is CrcRead<temp10>;

  // Quarter hours since midnight in the low byte (34 is 08:30), the high byte 0: a time of day.
  /** start time of the legionella protection (parameter 581) */
  @ext(0xd5, 0xf4, 0xfd)
  @inherit(crcr)
  model LegionellaStartTime {
    value: TTQ;
    @maxLength(1) ign: IGN;
  }

  /** primary sensor B24 of the plate exchanger; -100.0 when not fitted */
  @ext(0x72, 0x40, 0x0a)
  model PlateExchangerPrimaryTemp is CrcRead<otemp10>;

  // --- Status broadcast of the system manager (50 0A to 0xfe from 0xf1), passive ---
  // Last in this file on purpose. ebusd refuses, when it loads a file after a scan, a message
  // with the same source, target and ID as one already loaded, and stops reading the file there.
  // The boiler files 08.w.ga12.SW1200, 08.w.ga315.SW0315 and 08.w.ob.HW5103 have a Status of
  // their own from 0xf1, and ebusd loads the file of 08 before the one of 15: under a system
  // manager with one of those automats this message is refused, and placed here it is the only
  // one lost, every other message of the file loads. Evidence: status-broadcast-owner.
  //
  // The telegram KaStatus of the broadcast file decodes. Under a system manager it is sent by the
  // manager and carries the manager's state, not a boiler's; a boiler without a manager sends it
  // with the boiler's state, which KaStatus names. ebusd takes a passive message with a fixed
  // source before one without, and this file is loaded only where the manager answers the scan:
  // here this message gets the telegram, elsewhere KaStatus keeps it (and stays empty here).
  // Over ten days (85 534 telegrams, two boilers in cascade) the phase read 0, load and byte 6
  // were never available, and only BoilerDemand, Pump and DHWLoad were ever set. Pump was off
  // exactly while no room unit released heating; whether it is a pump or the release is not
  // separated. Evidence: kastatus-manager-fields.
  /** status the system manager broadcasts every 10 s */
  @passive
  @zz(BROADCAST)
  @qq(0xf1)
  @ext(0x50, 0x0a)
  model Status {
    /** status byte */
    Status1: UCH;

    OperatingPhase: operatingPhase;
    Ukn2_1: BI0;
    Ukn2_2: BI1;
    Ukn2_3: BI2;

    // Equal to the power request of the manager's heat demand (PowerDemand status 0x66 / 0xee
    // to at least one boiler) in 99.3 % of the telegrams; on before the flame and off while a
    // burner still fires after the request.
    /** the manager requests power from at least one boiler */
    @values(_onoff)
    BoilerDemand: BI3;

    @values(_onoff) GasValve1: BI4;
    @values(_onoff) GasValve2: BI5;
    @values(_onoff) Pump: BI6;
    @values(_onoff) Error: BI7;
    @values(_onoff) ManualStartUp: BI0;

    /** same bit as in the boiler status; never seen set in the manager's broadcast */
    @values(_onoff)
    PowerRequestTaken: BI1;

    Ukn3_3: BI2;
    @values(_onoff) Service: BI3;
    Ukn3_5: BI4;

    /** same bit as in the boiler status; never seen set in the manager's broadcast */
    @values(_onoff)
    PowerRequested: BI5;

    @values(_onoff) CircPump: BI6;

    // On from the start of a hot-water load (setpoint minus the switching difference) to its
    // end, and with the one-time load started on the display; the same bit of a boiler's own
    // status stays off. Whether it is the load pump or the load request is not separated.
    /** hot-water load of the manager */
    @values(_onoff)
    DHWLoad: BI7;

    /** burner load */
    Load: percent0;

    // Equal to the manager's DeCoupleTemp (70.0 for 70.2, 67.0 for 67.0, 45.0 for 45.1).
    /** de-couple sensor B22 (hydraulic separator or plate exchanger, secondary side) */
    DeCoupleTemp: temp1;

    // Byte 6 as in the boiler status (Status of wtc_inc, boiler-status-byte6); 0xff in every
    // telegram of the manager here.
    /** storage tank temperature; which sensor it is (buffer B10 or B11 on a WTC-A) is not established; not available without one */
    StorageTemp: temp1;

    /** domestic hot water temperature */
    DHWTemp: temp1;

    /** outside temperature */
    OutsideTemp: temp2;

    /** outside temperature, weighted over time */
    OutsideWeightedTemp: temp2;

    // The manager's HeatDemandTemp in whole degrees (70 for 70.4, 35 for 34.7).
    /** heat demand of the heating circuit */
    HeatDemandTemp: temp0;
  }
}
