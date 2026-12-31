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
// software 0216 and hardware 0101 (ZZ 0x08 from the file name), the first generation of the series.
// SW0216 in the file name makes ebusd load this file for that software only, in place of the
// controller file 08..hc, which is not meant for this boiler. Address 08 only: no cascade with this
// software is on record. Read only. Evidence: wtc15a-sw0216-forum-reads, wtc15a-sw0216-tool-screen.
//
// The status broadcast (50 0a) stays with KaStatus of the broadcast file, which decodes it on this
// software (evidence: wtc15a-sw0216-tool-screen), so no Status message is claimed here.
namespace ga216 {
  // Three boilers answered this very request (third-party data); the check byte at the end fits the six bytes each time. Coding: vendor tool.
  /** end-user settings of the boiler automat, EEPROM 0x3d to 0x43 */
  model UserSettings is Wolf.GaUserSettings;

  // --- Live values, one boiler in operation beside the window of the vendor's service tool (2013, third-party data), and a second
  // one with the burner off. The answers were read in groups, not one by one. Evidence: wtc15a-sw0216-tool-screen.

  /** flue gas temperature of the boiler automat, RAM 0x60 */
  @inherit(memr)
  @ext(0x3c, 0x01, 0x60)
  @Ebus.example("I31 34 °C on the tool", "50 00 3c 01 60", "00 22")
  model AutomatFlueGasTemp {
    /** flue gas temperature */
    FlueGasTemp: temp0s;
  }

  /** ionisation signal of the boiler automat, RAM 0x61 */
  @inherit(memr)
  @ext(0x3d, 0x01, 0x61)
  @Ebus.example("74 on the tool, burner on", "50 00 3d 01 61", "00 4a")
  @Ebus.example("second boiler, burner off", "50 00 3d 01 61", "00 03")
  model AutomatIonisation {
    /** ionisation signal, raw */
    Ionisation: UCH;
  }

  /** gas signal of the boiler automat, RAM 0x62 and 0x63 */
  @inherit(memr)
  @ext(0x8e, 0x11, 0x62)
  @Ebus.example("13.4 % on the tool", "50 00 8e 11 62", "00 00 43")
  @Ebus.example("second boiler, burner off", "50 00 8e 11 62", "00 00 00")
  model AutomatGasSignal {
    /** gas signal, high byte first */
    @unit("%")
    @divisor(5)
    GasSignal: UIR;
  }

  // 40 and 50 on the tool. The flow setpoint is also the last byte of the status broadcast, on both boilers.
  /** flow and hot-water setpoints of the boiler automat, RAM 0x6e and 0x6f */
  @inherit(memr)
  @ext(0x82, 0x11, 0x6e)
  @Ebus.example("40 °C and 50 °C on the tool", "50 00 82 11 6e", "00 28 32")
  model AutomatSetpoints {
    /** flow setpoint */
    SupplySetpoint: temp0;

    /** hot-water setpoint */
    DHWSetpoint: temp0;
  }

  // 1740 and 1740 on the tool: a step is 60 1/min, twice that of the later series.
  /** fan speed, set and actual of the boiler automat, RAM 0x70 and 0x71 */
  @inherit(memr)
  @ext(0x9c, 0x11, 0x70)
  @Ebus.example("1740 and 1740 1/min on the tool", "50 00 9c 11 70", "00 1d 1d")
  @Ebus.example("second boiler, burner off", "50 00 9c 11 70", "00 00 00")
  model AutomatFanSpeed {
    /** set fan speed */
    @unit("1/min")
    @factor(60)
    FanSpeedSet: UCH;

    /** actual fan speed */
    @unit("1/min")
    @factor(60)
    FanSpeedActual: UCH;
  }

  // 46, which the tool shows as 18 %.
  /** fan PWM signal of the boiler automat, RAM 0x7c */
  @inherit(memr)
  @ext(0x20, 0x01, 0x7c)
  @Ebus.example("18 % on the tool", "50 00 20 01 7c", "00 2e")
  @Ebus.example("second boiler, burner off", "50 00 20 01 7c", "00 00")
  model AutomatFanPWM {
    /** fan PWM signal, raw, 0.4 % a step */
    FanPWM: U1L;
  }

  /** range of the pump signal of the boiler automat, RAM 0x89 and 0x8a */
  @inherit(memr)
  @ext(0x65, 0x11, 0x89)
  @Ebus.example("60 % and 100 % on the tool", "50 00 65 11 89", "00 3c 64")
  model AutomatPumpSignalRange {
    /** lowest pump signal */
    @unit("%")
    Lowest: SCH;

    /** highest pump signal */
    @unit("%")
    Highest: UCH;
  }

  // The signal sent to the pump, not a measured speed.
  /** signal of the heating pump of the boiler automat, RAM 0xb3 */
  @inherit(memr)
  @ext(0xef, 0x01, 0xb3)
  @Ebus.example("64 % on the tool", "50 00 ef 01 b3", "00 40")
  model AutomatPumpSignal {
    /** signal of the heating pump */
    @unit("%")
    Value: UCH;
  }

  /** ionisation setpoint in force, raw of the boiler automat, RAM 0xc4 */
  @inherit(memr)
  @ext(0x98, 0x01, 0xc4)
  @Ebus.example("74 on the tool", "50 00 98 01 c4", "00 4a")
  model AutomatIonisationSetpoint {
    /** ionisation setpoint in force, raw */
    Value: UCH;
  }

  // Seconds, high byte first: 300 with the burner on, 5 min on the tool; on a second boiler, burner off, down by one a second.
  // The default page of the request is XRAM 0xff.
  /** burner cycle lock of the boiler automat, XRAM 0xff0a and 0xff0b */
  @inherit(memr)
  @ext(0x5e, 0x13, 0x0a)
  @Ebus.example("5 min on the tool, burner on", "50 00 5e 13 0a", "00 01 2c")
  @Ebus.example("second boiler, burner off", "50 00 5e 13 0a", "00 00 7f")
  model AutomatCycleLock {
    /** burner cycle lock */
    @unit("min")
    @divisor(60)
    Value: UIR;
  }

  // --- Alternate paths at the level service: a second path to values of KaStatus, which the boiler broadcasts, for a client that
  // wants to ask for them. Evidence: wtc15a-sw0216-tool-screen.

  /** outside temperature of the boiler automat, RAM 0x5f; KaStatus OutsideTemp */
  @auth("service")
  @inherit(memr)
  @ext(0x03, 0x01, 0x5f)
  @Ebus.example("I33 5 °C on the tool", "50 00 03 01 5f", "00 05")
  model AutomatOutsideTemp {
    /** outside temperature, sensor B1 */
    OutsideTemp: temp0s;
  }

  /** flow temperature of the boiler automat, RAM 0x68; KaStatus SupplyTemp */
  @auth("service")
  @inherit(memr)
  @ext(0x34, 0x01, 0x68)
  @Ebus.example("I30 40 °C on the tool", "50 00 34 01 68", "00 28")
  model AutomatSupplyTemp {
    /** flow temperature of the eSTB sensor */
    SupplyTemp: temp0s;
  }

  /** hot-water temperature of the boiler automat, RAM 0x6a; KaStatus DHWTemp */
  @auth("service")
  @inherit(memr)
  @ext(0x36, 0x01, 0x6a)
  @Ebus.example("I34 47 °C on the tool", "50 00 36 01 6a", "00 2f")
  model AutomatDHWTemp {
    /** hot-water temperature */
    DHWTemp: temp0s;
  }

  // The default page of the request is XRAM 0xff.
  /** burner load of the boiler automat, XRAM 0xff09; KaStatus Load */
  @auth("service")
  @inherit(memr)
  @ext(0xed, 0x03, 0x09)
  @Ebus.example("I11 39 % on the tool", "50 00 ed 03 09", "00 27")
  @Ebus.example("second boiler, burner off", "50 00 ed 03 09", "00 00")
  model AutomatLoad {
    /** burner load */
    @unit("%")
    Load: UCH;
  }

  // --- Memory reads whose meaning comes from the vendor service tool alone, table 0002360. The automat
  // answers 50 00. The flags and the fault code are on record from longer
  // reads, agree with the tool and were seen in one state, or only in part in both: wtc15a-sw0216-tool-screen.
  // Hypotheses at the user level NOT_YET_CONFIRMED, records of the workbench ---

  /** standby flag of the boiler automat, RAM 0x20; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatStandby is Wolf.HcGa315AutomatStandby;

  /** demand bits of the boiler automat, RAM 0x21; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatDemandBits is Wolf.HcGa315AutomatDemandBits;

  /** release bits of the boiler automat, RAM 0x22; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatReleaseBits is Wolf.HcGa216AutomatReleaseBits;

  /** inputs of the boiler automat, RAM 0x27; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatInputs is Wolf.HcGa315AutomatInputs;

  /** changeover valve of the boiler automat, RAM 0x28; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatChangeoverValve is Wolf.HcGa315AutomatChangeoverValve;

  /** outputs of the boiler automat, RAM 0x2b; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatOutputs is Wolf.HcGa315AutomatOutputs;

  /** ignition output of the boiler automat, RAM 0x2c; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatIgnition is Wolf.HcGa315AutomatIgnition;

  /** current fault code of the boiler automat, RAM 0x65; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatFaultCode is Wolf.HcAutomatFaultCode;

  /** fault counters 1 of the boiler automat, codes 68 to 62, EEPROM 0xa7 to 0xb0; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultCounters1 is Wolf.HcGa216FaultCounters1;

  /** fault counters 2 of the boiler automat, codes 61 to 44, EEPROM 0xb1 to 0xba; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultCounters2 is Wolf.HcGa216FaultCounters2;

  /** fault counters 3 of the boiler automat, codes 43 to 36, EEPROM 0xbb to 0xc4; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultCounters3 is Wolf.HcGa216FaultCounters3;

  /** fault counters 4 of the boiler automat, codes 35 to 31, EEPROM 0xc5 to 0xce; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultCounters4 is Wolf.HcGa216FaultCounters4;

  /** fault counters 5 of the boiler automat, codes 24 to 16, EEPROM 0xcf to 0xd8; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultCounters5 is Wolf.HcGa216FaultCounters5;

  /** fault counters 6 of the boiler automat, codes 15 to 11, EEPROM 0xd9 to 0xe2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultCounters6 is Wolf.HcGa216FaultCounters6;

  /** burner hours counted by the boiler automat since the last service, EEPROM 0xa3 to 0xa4; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatServiceHours is Wolf.HcGa216AutomatServiceHours;

  /** burner hours and starts since reset (I41, I40) and mains switch-ons of the boiler automat, EEPROM 0xe3 to 0xe6; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model Counters is Wolf.HcGa216Counters;

  /** operating hours, burner hours and burner starts of the boiler automat, EEPROM 0xee to 0xf5; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model TotalCounters is Wolf.HcGa216TotalCounters;

  /** place of the newest entry of the fault history of the boiler automat, EEPROM 0x9f; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultHistoryPointer is Wolf.HcGa216FaultHistoryPointer;

  /** fault history, entry 1, in memory order of the boiler automat, EEPROM 0x63 to 0x6c; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultHistoryEntry1 is Wolf.HcGa216FaultHistoryEntry1;

  /** fault history, entry 2, in memory order of the boiler automat, EEPROM 0x6d to 0x76; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultHistoryEntry2 is Wolf.HcGa216FaultHistoryEntry2;

  /** fault history, entry 3, in memory order of the boiler automat, EEPROM 0x77 to 0x80; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultHistoryEntry3 is Wolf.HcGa216FaultHistoryEntry3;

  /** fault history, entry 4, in memory order of the boiler automat, EEPROM 0x81 to 0x8a; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultHistoryEntry4 is Wolf.HcGa216FaultHistoryEntry4;

  /** fault history, entry 5, in memory order of the boiler automat, EEPROM 0x8b to 0x94; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultHistoryEntry5 is Wolf.HcGa216FaultHistoryEntry5;

  /** fault history, entry 6, in memory order of the boiler automat, EEPROM 0x95 to 0x9e; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model FaultHistoryEntry6 is Wolf.HcGa216FaultHistoryEntry6;

  /** heating-specialist parameters P11, P21, P31, P32, P34, P36, P37, P40, P41, P42, P43 and P51, EEPROM 0x17 to 0x22; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model InstallerParameters17 is Wolf.HcGa216InstallerParameters17;

  /** heating-specialist parameters P20, P22, P38, P39, P50, P52, P53, P60, P61 and P62, EEPROM 0x23 to 0x2e; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model InstallerParameters18 is Wolf.HcGa216InstallerParameters18;

  /** heating-specialist parameters P13, P14, P15, P16, P17, P18, P23, P30, P33, P35, P70, A7 and the rating at ignition, EEPROM 0x30 to 0x3b; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model InstallerParameters19 is Wolf.HcGa216InstallerParameters19;

  // The next three go to f6, the second participant of the automat, as the vendor tool sends them. For a single boiler only: with a system manager
  // or a WCM-SOL on the bus, f6 is that device.

  /** heat demand of heating circuits 1 to 8 in the boiler automat, XRAM 0xbb to 0xc2; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @zz(0xf6)
  model CircuitDemands is Wolf.HcGa216CircuitDemands;

  /** state of heating circuits 1 to 8 in the boiler automat, XRAM 0xac to 0xb3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @zz(0xf6)
  model CircuitStates is Wolf.HcGa216CircuitStates;

  /** flow setpoint of the whole system in the boiler automat, XRAM 0xc3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  @zz(0xf6)
  model SystemSetpoint is Wolf.HcGa216SystemSetpoint;
}
