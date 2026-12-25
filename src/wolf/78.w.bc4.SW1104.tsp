import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";
import "./hypotheses_inc.tsp";

using Ebus;
using Ebus.Num;

namespace Wolf;

// Register and memory reads addressed to the fourth boiler (ZZ 0x78 from the file name).
// Established on automats that answer the scan with software 1104 (WTC-GB, WCM-CPU): their
// register set (50 22) and their memory layout (50 00, symbol table WH11928). An automat
// with software 0315 (WTC 25-A) answers the same memory requests with other contents, and
// the registers of other software are not established: SW1104 in the file name makes ebusd
// load this file for that software only. The circuit name stays the part before it.
// Boiler address D (P12) of a cascade: master 0x73, slave 0x78, from the vendor's
// address tables; the layout is that of the first two boilers, read at 08 and 18 (evidence:
// larger-cascades).
namespace bc4 {
  // Heat demand, passive: sent by the cascade manager (QQ 0x10, the master address of the
  // system manager) to the master address of this boiler (ZZ 0x73). ebusd loads a file for a
  // scanned slave address only, hence the message is here.

  /** heat demand of the cascade manager to the fourth boiler */
  @passive
  @qq(0x10)
  @zz(0x73)
  model PowerDemand is Wolf.PowerDemand;

  /** burner hours since the last service (maintenance counter i46) */
  @ext(0x0a, 0xbc, 0x02)
  @inherit(crcr)
  model BurnerServiceHours {
    @factor(10)
    value: hours;
  }

  // --- Information values read with 50 22 (WTC display "i" codes) ---

  /** flow temperature (info value i35) */
  model SupplyTemp is Wolf.SupplyTemp;

  /** return temperature (info value i37) */
  model ReturnTemp is Wolf.ReturnTemp;

  /** flue gas temperature (info value i31) */
  model FlueGasTemp is Wolf.FlueGasTemp;

  /** outside temperature (info value i33) */
  model OutsideTemp is Wolf.OutsideTemp;

  /** domestic hot water temperature (info value i34) */
  model DHWTemp is Wolf.DHWTemp;

  /** hydraulic separator temperature (info value i39) */
  model HydraulicSeparatorTemp is Wolf.HydraulicSeparatorTemp;

  // Composite read: three consecutive information temperatures read in one 50 22 telegram
  // (7-byte ID, compatible with stock ebusd); each field fills its single-register message.

  /** outside, flow and hot-water information temperatures, read in one telegram, distributed to their messages */
  @crc(0x5c, 0x0c, 0x00, 0x0d, 0x00, 0x0e, 0x00)
  @inherit(crcr)
  model InfoTemperatures {
    @fills(OutsideTemp)
    outside: otemp10;

    @fills(SupplyTemp)
    supply: otemp10;

    @fills(DHWTemp)
    dhw: otemp10;
  }

  /** WCM-CPU software version (info value i44) */
  model SoftwareVersionCPU is Wolf.SoftwareVersionCPU;

  /** WCM-CUI software version (info value i45) */
  model SoftwareVersionCUI is Wolf.SoftwareVersionCUI;

  /** operating hours, burner hours and burner starts */
  model Counters is Wolf.Counters;

  /** event counters: burner hours and ignitions of the day, switch-ons, resets, shut-offs */
  model EventCounters is Wolf.EventCounters;

  /** return, flue gas, flow and outside temperature */
  model Temperatures is Wolf.Temperatures;

  /** burner load, ionisation signal and pump speed */
  model Operation is Wolf.Operation;

  /** fan set speed, actual speed in 1/s (info value i23) and PWM drive */
  model FanOperation is Wolf.FanOperation;

  /** input bits: air pressure switch, flame */
  model Inputs is Wolf.Inputs;

  /** output bits: gas valves, ignition, MFA1 */
  model Outputs is Wolf.Outputs;

  // --- Heating-specialist parameters (P12 to P70), EEPROM 0x1b to 0x51, read only ---

  /** heating-specialist parameters: flow temperature limits, special level, service interval, ignition rating */
  model InstallerParameters1 is Wolf.InstallerParameters1;

  /** heating-specialist parameters: flue gas switch-off temperature, boiler and pump rating limits in heating operation */
  model InstallerParameters2 is Wolf.InstallerParameters2;

  /** heating-specialist parameters: flow to return difference, pump run-on after heating, hot-water excess */
  model InstallerParameters3 is Wolf.InstallerParameters3;

  /** heating-specialist parameters: boiler and pump rating and pump run-on in hot-water operation */
  model InstallerParameters4 is Wolf.InstallerParameters4;

  /** heating-specialist parameters: address of the boiler in the cascade; the byte at EEPROM 0x51 (seventh data byte, not decoded) is the check byte of the block 0x1b to 0x50 */
  model InstallerParameters5 is Wolf.InstallerParameters5;

  /** heating-specialist parameters P40, P49 and P51, EEPROM 0x30 to 0x3b */
  model InstallerParameters6 is Wolf.InstallerParameters6;

  /** heating-specialist parameters P14, P15 and P23, EEPROM 0x3e to 0x49 */
  model InstallerParameters7 is Wolf.InstallerParameters7;

  /** heating-specialist parameters P11, P20, P43 and P71, EEPROM 0x4b to 0x4e and 0x23 */
  model InstallerParameters8 is Wolf.InstallerParameters8;

  /** heating-specialist parameters P13, P16 and P17, EEPROM 0x47 and 0x48, on a boiler without flue gas damper */
  @condition(InstallerParameters8.FlueGasDamper, "0")
  model InstallerParameters9 is Wolf.InstallerParameters9;

  // --- Manufacturer settings (S codes), EEPROM 0x02 to 0x17, raw values, read only ---

  /** manufacturer settings of the boiler automat (S codes), EEPROM 0x02 to 0x0d, raw values */
  model ManufacturerSettings1 is Wolf.ManufacturerSettings1;

  /** manufacturer settings of the boiler automat (S codes), EEPROM 0x0e to 0x17, raw values */
  model ManufacturerSettings2 is Wolf.ManufacturerSettings2;

  // --- Fault counters, EEPROM 0x0196 to 0x01d7 ---

  /** fault counters, numbers 57 to 51 */
  model FaultCounters1 is Wolf.FaultCounters1;

  /** fault counters, numbers 49 to 45 */
  model FaultCounters2 is Wolf.FaultCounters2;

  /** fault counters, numbers 44 to 38 */
  model FaultCounters3 is Wolf.FaultCounters3;

  /** fault counters, numbers 37 to 33 */
  model FaultCounters4 is Wolf.FaultCounters4;

  /** fault counters, numbers 32 to 23 */
  model FaultCounters5 is Wolf.FaultCounters5;

  /** fault counters, numbers 22 to 15 */
  model FaultCounters6 is Wolf.FaultCounters6;

  /** fault counters, numbers 14 to 11 */
  model FaultCounters7 is Wolf.FaultCounters7;

  // --- Fault history, EEPROM 0x0200 to 0x0231 ---

  /** fault history: address of the last byte written */
  @ext(0x1c, 0x06, 0x02, 0x12, 0x00)
  model FaultHistoryPointer is Wolf.FaultHistoryPointer;

  /** fault history slot 1 */
  @ext(0x5a, 0x06, 0x02, 0x72, 0x02)
  model FaultHistorySlot1 is FaultHistorySlot;

  /** fault history slot 2 */
  @ext(0x52, 0x06, 0x02, 0x72, 0x0a)
  model FaultHistorySlot2 is FaultHistorySlot;

  /** fault history slot 3 */
  @ext(0x4a, 0x06, 0x02, 0x72, 0x12)
  model FaultHistorySlot3 is FaultHistorySlot;

  /** fault history slot 4 */
  @ext(0x42, 0x06, 0x02, 0x72, 0x1a)
  model FaultHistorySlot4 is FaultHistorySlot;

  /** fault history slot 5 */
  @ext(0x7a, 0x06, 0x02, 0x72, 0x22)
  model FaultHistorySlot5 is FaultHistorySlot;

  /** fault history slot 6 */
  @ext(0x72, 0x06, 0x02, 0x72, 0x2a)
  model FaultHistorySlot6 is FaultHistorySlot;

  // --- memory reads whose meaning comes from the vendor service tool alone (symbol table
  // WH11928): hypotheses at the user level NOT_YET_CONFIRMED, answered by the test boilers
  // (evidence ebusd-test-session-2026-12-18); records h026 to h029 of the workbench ---

  /** hot-water demand of the boiler automat, RAM 0x21 bit 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatDHWDemand is Wolf.HcAutomatDHWDemand;

  /** heating release of the boiler automat, RAM 0x25 bit 1; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatHeatingRelease is Wolf.HcAutomatHeatingRelease;

  /** current fault code of the boiler automat, RAM 0x65; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatFaultCode is Wolf.HcAutomatFaultCode;

  /** hot-water temperature of the boiler automat, RAM 0x6a; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatDHWTemp is Wolf.HcAutomatDHWTemp;

  /** burner hours at the last service, EEPROM 0x305 to 0x306 */
  model BurnerHoursAtService is Wolf.BurnerHoursAtService;

  /** end-user settings of the boiler automat, EEPROM 0x300 to 0x304; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model UserSettings is Wolf.HcBcUserSettings;

  /** counters of wrong addresses and unknown fault codes, EEPROM 0x192 to 0x195; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model ErrorEventCounters is Wolf.HcBcErrorEventCounters;

  /** burner cycle lock of the boiler automat, XRAM 0xf0b3 and 0xf0b4; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatCycleLock is Wolf.HcBcAutomatCycleLock;

  /** hot-water setpoint in force of the boiler automat, RAM 0x6f; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model AutomatDHWSetpoint is Wolf.HcBcAutomatDHWSetpoint;
}
