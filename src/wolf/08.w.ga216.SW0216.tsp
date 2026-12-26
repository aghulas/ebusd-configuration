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
// software is on record. Read only. Evidence: wtc15a-sw0216-forum-reads.
//
// The status broadcast (50 0a) stays with KaStatus of the broadcast file, which decodes it on this
// software; its bytes are not on record, so no Status message is claimed here.
namespace ga216 {
  // One boiler answered this very request (third-party data); the check byte 7d fits the six bytes. The
  // answer is given without its first byte, so there is no example. Place and coding: vendor tool.
  /** end-user settings of the boiler automat, EEPROM 0x3d to 0x43 */
  model UserSettings is Wolf.GaUserSettings;

  // --- Memory reads whose meaning comes from the vendor service tool alone, table 0002360. The automat
  // answers 50 00. Some bytes are on record from longer reads, each noted in its record.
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

  /** outside temperature of the boiler automat, RAM 0x5f; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatOutsideTemp is Wolf.HcGa12AutomatOutsideTemp;

  /** flue gas temperature of the boiler automat, RAM 0x60; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatFlueGasTemp is Wolf.HcGa12AutomatFlueGasTemp;

  /** ionisation signal of the boiler automat, RAM 0x61; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatIonisation is Wolf.HcGaAutomatIonisation;

  /** gas signal of the boiler automat, RAM 0x62 and 0x63; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatGasSignal is Wolf.HcGaAutomatGasSignal;

  /** current fault code of the boiler automat, RAM 0x65; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatFaultCode is Wolf.HcAutomatFaultCode;

  /** flow temperature of the boiler automat, RAM 0x68; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatSupplyTemp is Wolf.HcGa12AutomatSupplyTemp;

  /** hot-water temperature of the boiler automat, RAM 0x6a; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatDHWTemp is Wolf.HcGaAutomatDHWTemp;

  /** flow and hot-water setpoints of the boiler automat, RAM 0x6e and 0x6f; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatSetpoints is Wolf.HcGaAutomatSetpoints;

  /** fan speed, set and actual of the boiler automat, RAM 0x70 and 0x71; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatFanSpeed is Wolf.HcGa216AutomatFanSpeed;

  /** fan PWM signal of the boiler automat, RAM 0x7c; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatFanPWM is Wolf.HcGa216AutomatFanPWM;

  /** range of the pump signal of the boiler automat, RAM 0x89 and 0x8a; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatPumpSignalRange is Wolf.HcGa216AutomatPumpSignalRange;

  /** signal of the heating pump of the boiler automat, RAM 0xb3; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatPumpSignal is Wolf.HcGa216AutomatPumpSignal;

  /** ionisation setpoint in force, raw of the boiler automat, RAM 0xc4; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatIonisationSetpoint is Wolf.HcGa315AutomatIonisationSetpoint;

  /** burner load of the boiler automat, XRAM 0xff09; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatLoad is Wolf.HcGa216AutomatLoad;

  /** burner cycle lock of the boiler automat, XRAM 0xff0a and 0xff0b; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatCycleLock is Wolf.HcGa216AutomatCycleLock;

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

  /** counters of the day and mains switch-ons of the boiler automat, EEPROM 0xe3 to 0xe6; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatEventCounters is Wolf.HcGa216AutomatEventCounters;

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
