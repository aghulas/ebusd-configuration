import "@ebusd/ebus-typespec";
import "../opdata_inc.tsp";
import "../net_inc.tsp";
import "./wtc_inc.tsp";
using Ebus;
using Ebus.Num;

namespace Wolf;

namespace Broadcast {
  /** default *b */
  @passive
  @zz(BROADCAST)
  model b {}

  /** default *w */
  @write
  @zz(BROADCAST)
  model w {}

  // From 0xf1. Where a system manager answers the scan, Status of its file takes the telegram (the
  // manager's state); a WTC-OB has Status of its own file. Evidence: kastatus-manager-fields.
  /** boiler status broadcast by the WTC */
  @inherit(b)
  @Ebus.example(
    "oil boiler WTC-OB: burner status follows the H1 release, circulation pump the diverter valve on the radiator side",
    "50 0a 01 00 00 42 00 54 ff 6c 00 09 b3 07 33"
  )
  @Ebus.example(
    "oil boiler WTC-OB, reported as burner running: phase 3 and no flame bit, time not given",
    "50 0a 01 03 00 42 63 48 ff 6c 00 09 b3 07 33"
  )
  model KaStatus is Status;

  @inherit(b)
  model RcTarget is Opdata_inc.RcTarget;

  @inherit(b)
  model RcOperation is Opdata_inc.RcOperation;

  @inherit(b)
  model ControlCmd is Opdata_inc.ControlCmd;

  // The clock master takes the time over as sent, seconds included: send at second 00 of the
  // minute it carries, or the installation runs late until the next broadcast.

  /** date and time set for the whole installation */
  @inherit(w)
  @ext(0x7, 0)
  model Datetime {
    outsidetemp: global.temp2;
    time: global.btime;
    date: global.bdate;
  }

  union _includes {
    Net_inc,
  }
}

// Circuit ka of the system manager (15.w.ka): its status broadcast is here, not in its own file.
@zz(0x15)
namespace ka {
  // --- Status broadcast of the system manager (50 0A to 0xfe from 0xf1), passive ---
  // The boiler files 08.w.ga12.SW1200, 08.w.ga315.SW0315 and 08.w.ob.HW5103 have a Status of
  // their own with the same source, target and ID. After a scan ebusd loads one file per address,
  // the file of 08 before the one of 15, refuses a message whose key is already taken by an
  // available one and stops reading that file there; it decodes a received telegram with the
  // first available message of the key. This file is read before any scan file of the lot, so
  // this message comes first. It is available only while address 15 answered the scan as
  // Kromschroeder (manufacturer 0x50), the system manager of this lot: under a manager it takes
  // the telegram whichever automat sits at 08, without a manager the Status of the boiler file
  // (or KaStatus) does. The Status of those boiler files is conditional too (on the scan answer
  // at 08): ebusd refuses a message only next to an unconditional one with the same key, so both
  // load whichever file comes first. Evidence: status-broadcast-owner.
  //
  // Under a system manager the telegram is sent by the manager and carries the manager's state,
  // not a boiler's; a boiler without a manager sends it with the boiler's state, which KaStatus
  // names. Over ten days (85 534 telegrams, two boilers in cascade) the phase read 0, load and
  // byte 6 were never available, and only BoilerDemand, Pump and DHWLoad were ever set. Pump was
  // off exactly while no room unit released heating; whether it is a pump or the release is not
  // separated. Evidence: kastatus-manager-fields.
  /** status the system manager broadcasts every 10 s */
  @passive
  @zz(BROADCAST)
  @qq(0xf1)
  @ext(0x50, 0x0a)
  @conditionExt(Id.Id.mf, 0x15, "80")
  @Ebus.example(
    "sent by the system manager: decoded as ka/Status from 3.0.0, KaStatus before",
    "50 0a 01 00 40 00 ff 50 ff 33 00 0b cd 0c 24"
  )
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
