import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";
import "./ob_inc.tsp";

using Ebus;
using Ebus.Num;

namespace Wolf;

// Boiler 1 (ZZ 0x08 from the file name): an oil boiler automat WTC-OB, hardware 5103. The reads are in Ob_inc.
namespace ob {
  // --- Status broadcast (50 0A to 0xfe from 0xf1), passive ---
  // Conditional on purpose: the condition holds wherever this file is loaded (it is selected by
  // that scan answer), and a conditional message is not refused by ebusd next to another
  // conditional one with the same key. ka/Status of the broadcast file has this key, and takes
  // the telegram while a system manager (Kromschroeder at 15) answers the scan; without the
  // condition ebusd would refuse this message where it loads the file of 15 first, and stop
  // reading this file at it. Evidence: status-broadcast-owner.
  // The telegram KaStatus of the broadcast file decodes, with the meaning of the bytes on this
  // boiler. ebusd takes a passive message with a fixed source before one without, and this file
  // is loaded for hardware 5103 only: on the WTC-OB this message gets the telegram, elsewhere
  // KaStatus keeps it (and stays empty on the WTC-OB). The source 0xf1 and the bits are those of
  // one boiler without system manager. Byte 6 read 0xff in every telegram, although that boiler
  // has a flue gas sensor; bits not named here were never seen set in 13 days.
  /** status the oil boiler broadcasts every 30 s */
  @passive
  @zz(BROADCAST)
  @qq(0xf1)
  @ext(0x50, 0x0a)
  @conditionExt(Id.Id.mf, 0x08, "80")
  @Ebus.example(
    "burner off, H1 released, diverter on the radiators",
    "50 0a 01 00 00 42 00 54 ff 6c 00 09 b3 07 33"
  )
  @Ebus.example(
    "oil boiler WTC-OB, reported as burner running: phase 3 and no flame bit, time not given",
    "50 0a 01 03 00 42 63 48 ff 6c 00 09 b3 07 33"
  )
  model Status {
    /** status byte */
    Status1: UCH;

    /** operating phase (info value i10) */
    @values(Wolf._oilOperatingPhase)
    OperatingPhase: UCH;

    Ukn2_1: BI0;
    Ukn2_2: BI1;
    Ukn2_3: BI2;
    @values(Wolf._onoff) Flame: BI3;
    @values(Wolf._onoff) SolenoidValve1: BI4;
    @values(Wolf._onoff) SolenoidValve2: BI5;
    Ukn2_7: BI6;

    /** set during the cutoff of a warning W12 (phase 12), seen once */
    @values(Wolf._onoff)
    Cutoff: BI7;

    Ukn3_1: BI0;

    /** heating release from input H1 */
    @values(Wolf._onoff)
    HeatingRelease: BI1;

    Ukn3_3: BI2;
    Ukn3_4: BI3;
    Ukn3_5: BI4;
    Ukn3_6: BI5;
    @values(Wolf._onoff) DiverterHeating: BI6;
    @values(Wolf._onoff) DiverterDHW: BI7;

    /** burner load */
    Load: percent0;

    /** boiler flow temperature */
    SupplyTemp: temp1;

    // Byte 6, typed as on the other boilers' status (boiler-status-byte6); 0xff on this boiler.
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

  // Heat demand, passive: sent by the cascade manager (QQ 0x10, the master address of the system manager)
  // to the master address of this boiler. A boiler that stands alone receives none: the message is
  // available only where address 15 answered the scan as Kromschroeder. No telegram to this automat is
  // on record (evidence: mixed-cascades).

  /** heat demand of the cascade manager to the first boiler */
  @passive
  @qq(0x10)
  @zz(0x03)
  @conditionExt(Id.Id.mf, 0x15, "80")
  model PowerDemand is Wolf.PowerDemand;

  // Second paths to values the Status broadcast carries, each matched against
  // the panel of the same WTC-OB 18-B (evidence wtc-ob-18b-owner-reads). Status is a broadcast
  // ebusd receives and cannot ask for: these registers are the one path a client can poll for
  // the phase and the flame. Where a system manager answers the scan, the broadcast fills
  // ka/Status and Status here stays empty; the registers are read from the automat all the same.

  // Register 0x0175: answered 0, 3, 5, 7 across a burner start as the panel's i10 stepped.
  /** operating phase (info value i10); Status OperatingPhase */
  @auth("service")
  @ext(0x85, 0x75, 0x01)
  @inherit(crcr)
  @Ebus.example("panel i10 7", "50 22 85 75 01", "07 00")
  model OperatingPhaseRegister {
    @values(Wolf._oilOperatingPhase)
    value: UIN;
  }

  // Register 0x0051: 0 before the start, 1 from the safety time (phase 4) on, as the panel's
  // i32 (manual 83314005 p. 46: flame signal, 0 no flame, 1 flame).
  /** flame signal (info value i32); Status Flame */
  @auth("service")
  @ext(0x94, 0x51, 0x00)
  @inherit(crcr)
  @Ebus.example("panel i32 1", "50 22 94 51 00", "01 00")
  model FlameSignal {
    @values(Wolf._onoff)
    value: UIN;
  }

  union _includes {
    Ob_inc,
  }
}
