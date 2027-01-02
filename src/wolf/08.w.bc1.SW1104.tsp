import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";
import "./hypotheses_inc.tsp";

using Ebus;
using Ebus.Num;

namespace Wolf;

// Register and memory reads addressed to the first boiler (ZZ 0x08 from the file name).
// Established on automats that answer the scan with software 1104 (WTC-GB, WCM-CPU): their
// register set (50 22) and their memory layout (50 00, symbol table WH11928). An automat
// with software 0315 (WTC 25-A) answers the same memory requests with other contents, and
// the registers of other software are not established: SW1104 in the file name makes ebusd
// load this file for that software only. The circuit name stays the part before it.
namespace bc1 {
  // Heat demand, passive: sent by the cascade manager (QQ 0x10, the master address of the
  // system manager) to the master address of this boiler (ZZ 0x03). ebusd loads a file for a
  // scanned slave address only, hence the message is here.

  /** heat demand of the cascade manager to the first boiler */
  @passive
  @qq(0x10)
  @zz(0x03)
  @Ebus.example(
    "status 85, heatdemandtemp 49.1, modulation 0.0, dhwsettemp 8.0",
    "05 07 55 05 12 03 00 80 00 10 ff"
  )
  model PowerDemand is Wolf.PowerDemand;

  /** burner hours since the last service (maintenance counter i46) */
  @ext(0x0a, 0xbc, 0x02)
  @inherit(crcr)
  @Ebus.example("value 440", "50 22 0a bc 02", "2c 00")
  model BurnerServiceHours {
    @factor(10)
    value: hours;
  }

  // --- Information values read with 50 22 (WTC display "i" codes) ---

  /** flow temperature (info value i35) */
  @Ebus.example("value 50.0", "50 22 28 0d 00", "f4 01")
  model SupplyTemp is Wolf.SupplyTemp;

  /** return temperature (info value i37) */
  @Ebus.example("value 57.0", "50 22 24 16 00", "3a 02")
  model ReturnTemp is Wolf.ReturnTemp;

  /** flue gas temperature (info value i31) */
  @Ebus.example("value 39.0", "50 22 09 45 01", "86 01")
  model FlueGasTemp is Wolf.FlueGasTemp;

  /** outside temperature (info value i33) */
  @Ebus.example("value 11.0", "50 22 74 0c 00", "6e 00")
  model OutsideTemp is Wolf.OutsideTemp;

  /** domestic hot water temperature (info value i34) */
  @Ebus.example("value -40.0", "50 22 cc 0e 00", "70 fe")
  model DHWTemp is Wolf.DHWTemp;

  /** hydraulic separator temperature (info value i39) */
  @Ebus.example("value -40.0", "50 22 66 86 02", "70 fe")
  model HydraulicSeparatorTemp is Wolf.HydraulicSeparatorTemp;

  /** flow temperature differential of the boiler automat (P32), in K */
  @Ebus.example("value 4.0", "50 22 84 22 00", "28 00")
  model FlowDifferential is Wolf.FlowDifferential;

  /** outside sensor in the stored configuration of the boiler (P10), off or on */
  @Ebus.example("value on", "50 22 8e d2 0e", "33 00")
  model OutsideSensorConfigured is Wolf.OutsideSensorConfigured;

  // Composite read: three consecutive information temperatures read in one 50 22 telegram
  // (7-byte ID, compatible with stock ebusd); each field fills its single-register message.

  /** outside, flow and hot-water information temperatures, read in one telegram, distributed to their messages */
  @crc(0x5c, 0x0c, 0x00, 0x0d, 0x00, 0x0e, 0x00)
  @inherit(crcr)
  @Ebus.example(
    "outside 12.0, supply 60.0, dhw -40.0",
    "50 22 f0 0c 00 0d 00 0e 00",
    "78 00 58 02 70 fe"
  )
  model InfoTemperatures {
    @fills(OutsideTemp)
    outside: otemp10;

    @fills(SupplyTemp)
    supply: otemp10;

    @fills(DHWTemp)
    dhw: otemp10;
  }

  /** WCM-CPU software version (info value i44) */
  @Ebus.example("value 11 04", "50 22 45 99 01", "11 04")
  model SoftwareVersionCPU is Wolf.SoftwareVersionCPU;

  /** WCM-CUI software version (info value i45) */
  @Ebus.example("value 11 04", "50 22 a1 9a 01", "11 04")
  model SoftwareVersionCUI is Wolf.SoftwareVersionCUI;

  /** operating hours, burner hours and burner starts */
  @Ebus.example(
    "firstbyte 0, operatinghours 87175, burnerhours 20196, burnerstarts 187273",
    "50 00 26 06 01 72 e6",
    "00 87 54 01 e4 4e 89 db 02"
  )
  model Counters is Wolf.Counters;

  /** event counters: burner hours and ignitions of the day, switch-ons, resets, shut-offs */
  @Ebus.example(
    "firstbyte 0, burnerhourstoday 0, ignitionstoday 0, poweroncount 221, ukn6 4, resetcount 1471, shutoffcount 1",
    "50 00 d4 06 01 d2 d8",
    "00 00 00 dd 00 00 04 00 00 bf 05 00 01 00 00"
  )
  model EventCounters is Wolf.EventCounters;

  /** return, flue gas, flow and outside temperature */
  @Ebus.example(
    "firstbyte 0, returntemp 60, fluegastemp 52, supplytemp 63, outsidetemp 15",
    "50 00 40 11 62 01 68 01 6c",
    "00 3c 34 3f 0f"
  )
  model Temperatures is Wolf.Temperatures;

  /** burner load, ionisation signal and pump speed */
  @Ebus.example(
    "firstbyte 0, pumpspeed 0",
    "50 00 d1 03 b2 03 d5 01 ed",
    "00 00 00 00"
  )
  model Operation is Wolf.Operation;

  /** fan set speed, actual speed in 1/s (info value i23) and PWM drive */
  @Ebus.example(
    "firstbyte 0, fanspeedset 0, fanspeedactual 0, fanpwm 0",
    "50 00 56 03 de 01 77 01 7e",
    "00 00 00 00"
  )
  model FanOperation is Wolf.FanOperation;

  /** input bits: air pressure switch, H1, H2, flame */
  @Ebus.example(
    "firstbyte 0, ukn0 1, airpressureswitch off, ukn2 1, ukn3 1, ukn4 1, ukn5 0, flame on, ukn7 1",
    "50 00 7b 01 27",
    "00 dd"
  )
  model Inputs is Wolf.Inputs;

  /** output bits: gas valves, ignition, MFA1, MFA2, pump */
  @Ebus.example(
    "firstbyte 0, gasvalvesbit0 on, ignition off, gasvalvesbit2 on, gasvalvesbit3 on, mfa1 on, ukn5 1, ukn6 1, ukn7 1",
    "50 00 77 01 2b",
    "00 fd"
  )
  model Outputs is Wolf.Outputs;

  // --- Heating-specialist parameters (P12 to P70), EEPROM 0x1b to 0x51, read only ---

  /** heating-specialist parameters: flow temperature limits, special level, service interval, ignition rating */
  @Ebus.example(
    "firstbyte 0, supplymaxtemp 80, supplymintemp 8, specialleveltemp 60, serviceinterval 4000, ignitionload 37",
    "50 00 df b2 1b",
    "00 50 08 44 00 0c 0a 02 3c 00 28 5c 25"
  )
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
  @condition(InstallerParameters8.FirstByte, "0")
  @condition(InstallerParameters8.FlueGasDamper, "0")
  model InstallerParameters9 is Wolf.InstallerParameters9;

  // --- One setting by itself, written with the check byte of its block, user level "boiler" ---

  /** write to the EEPROM of this automat, sent to its master address, user level "boiler" */
  @write
  @auth("boiler")
  @zz(0x03)
  @base(MF, 0x01)
  model memwb {}

  /** flow switching difference (parameter P32) */
  @inherit(memr, memwb)
  model SupplySwitchDiff is Wolf.SupplySwitchDiff;

  /** maximum flow temperature (parameter P31) */
  @inherit(memr, memwb)
  model SupplyMaxTemp is Wolf.BoilerSupplyMaxTemp;

  /** minimum flow temperature (parameter P30) */
  @inherit(memr, memwb)
  model SupplyMinTemp is Wolf.BoilerSupplyMinTemp;

  /** special level in heating operation (parameter P18) */
  @inherit(memr, memwb)
  model SpecialLevelTemp is Wolf.SpecialLevelTemp;

  /** outside sensor correction (parameter P20) */
  @inherit(memr, memwb)
  model OutsideTempCorrection is Wolf.OutsideTempCorrection;

  /** service interval, in burner hours (parameter P70) */
  @inherit(memr, memwb)
  model ServiceInterval is Wolf.ServiceInterval;

  /** minimum pump rating in heating operation (parameter P44) */
  @inherit(memr, memwb)
  model PumpLoadMin is Wolf.PumpLoadMin;

  /** maximum pump rating in heating operation (parameter P45) */
  @inherit(memr, memwb)
  model PumpLoadMax is Wolf.PumpLoadMax;

  /** interval of the pump control (parameter P49) */
  @inherit(memr, memwb)
  model PumpControlInterval is Wolf.PumpControlInterval;

  /** flow to return temperature difference of the pump control (parameter P48) */
  @inherit(memr, memwb)
  model FlowReturnDiffTemp is Wolf.FlowReturnDiffTemp;

  /** continuous run of the pump in heating operation (parameter P40) */
  @inherit(memr)
  model PumpContinuous is Wolf.PumpContinuous;

  /** pump run-on time after heating operation (parameter P41) */
  @inherit(memr, memwb)
  model PumpRunOnHeating is Wolf.PumpRunOnHeating;

  /** hot-water switching difference (parameter P51), as the panel shows it */
  @inherit(memr, memwb)
  model DHWSwitchDiff is Wolf.DHWSwitchDiff;

  /** flow temperature excess while the hot water is loaded (parameter P50) */
  @inherit(memr, memwb)
  model DHWBoostTemp is Wolf.DHWBoostTemp;

  /** pump rating in hot-water operation (parameter P46) */
  @inherit(memr, memwb)
  model PumpLoadDHW is Wolf.PumpLoadDHW;

  /** pump run-on time after hot-water operation (parameter P42) */
  @inherit(memr, memwb)
  model PumpRunOnDHW is Wolf.PumpRunOnDHW;

  /** mode of the pump control (parameter P43) */
  @inherit(memr, memwb)
  model PumpControlMode is Wolf.PumpControlMode;

  /** burner short-cycle lock (parameter P34): 0 where the panel shows --- */
  @inherit(memr, memwb)
  model BurnerBlockingTime is Wolf.BurnerBlockingTime;

  /** function of the output MFA2 (parameter P14) */
  @inherit(memr, memwb)
  model FunctionMFA2 is Wolf.FunctionMFA2;

  /** function of the output VA1 (parameter P15) */
  @inherit(memr, memwb)
  model FunctionVA1 is Wolf.FunctionVA1;

  /** control difference at the low-loss header or the plate heat exchanger (parameter P47) */
  @inherit(memr)
  model PumpControlDiff is Wolf.PumpControlDiff;

  /** frost protection of the installation (parameter P23) */
  @inherit(memr, memwb)
  model FrostProtectionTemp is Wolf.BoilerFrostProtectionTemp;

  /** minimum boiler rating (parameter P36) */
  @inherit(memr, memwb)
  model LoadMin is Wolf.LoadMin;

  /** maximum rating in heating operation (parameter P37) */
  @inherit(memr, memwb)
  model LoadMaxHeating is Wolf.LoadMaxHeating;

  /** maximum rating in hot-water operation (parameter P38) */
  @inherit(memr, memwb)
  model LoadMaxDHW is Wolf.LoadMaxDHW;

  /** rating during the heating delay (parameter A14) */
  @inherit(memr, memwb)
  model LoadHeatingDelay is Wolf.LoadHeatingDelay;

  /** pump rating during pre-purge (parameter A33) */
  @inherit(memr, memwb)
  model PumpLoadPrePurge is Wolf.PumpLoadPrePurge;

  // With a flue gas damper the boiler imposes P13, P16 and P17: only without one, as InstallerParameters9.
  /** function of the input H1 (parameter P16) */
  @inherit(memr, memwb)
  @condition(InstallerParameters8.FirstByte, "0")
  @condition(InstallerParameters8.FlueGasDamper, "0")
  model FunctionH1 is Wolf.FunctionH1;

  /** function of the input H2 (parameter P17) */
  @inherit(memr)
  @condition(InstallerParameters8.FirstByte, "0")
  @condition(InstallerParameters8.FlueGasDamper, "0")
  model FunctionH2 is Wolf.FunctionH2;

  /** function of the output MFA1 (parameter P13) */
  @inherit(memr)
  @condition(InstallerParameters8.FirstByte, "0")
  @condition(InstallerParameters8.FlueGasDamper, "0")
  model FunctionMFA1 is Wolf.FunctionMFA1;

  // --- Manufacturer settings (S codes), EEPROM 0x02 to 0x17, raw values, read only ---

  /** manufacturer settings of the boiler automat (S codes), EEPROM 0x02 to 0x0d, raw values */
  model ManufacturerSettings1 is Wolf.ManufacturerSettings1;

  /** manufacturer settings of the boiler automat (S codes), EEPROM 0x0e to 0x17, raw values */
  model ManufacturerSettings2 is Wolf.ManufacturerSettings2;

  // --- Fault counters, EEPROM 0x0196 to 0x01d7 ---

  /** fault counters, numbers 57 to 51 */
  @Ebus.example(
    "firstbyte 0, code57 20, code55 1, code53 1, code52 0, code51 0",
    "50 00 e2 06 01 92 96",
    "00 14 00 01 00 01 00 00 00 00 00"
  )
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
  @Ebus.example("firstbyte 0, value 561", "50 00 1c 06 02 12 00", "00 31 02")
  model FaultHistoryPointer is Wolf.FaultHistoryPointer;

  /** fault history slot 1 */
  @ext(0x5a, 0x06, 0x02, 0x72, 0x02)
  @Ebus.example(
    "firstbyte 0, number 12, kind warning, operatingphase BurnerInOperation, load 42, pumpspeed 100, boilertemp 94, fluegastemp 47, ionisation 19.8, returntemp 39",
    "50 00 5a 06 02 72 02",
    "00 8c 06 2a 64 5e 2f c6 27"
  )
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

  // --- register reads of the WCM-COM list (evidence wcm-com), answered in the register survey of
  // 2026-11-19 on both test boilers: h421 (confirmed) and hypothesis h422 of the workbench ---

  /** burner short-cycle lock (parameter P34): 0 where the panel shows --- */
  @Ebus.example("value 0", "50 22 9d 43 01", "00 00")
  model ShortCycleLock is Wolf.ShortCycleLock;

  /** maximum hot-water load of the boiler automat (P38), in %; hypothesis, not established */
  @auth("NOT_YET_CONFIRMED")
  model MaxDHWLoad is Wolf.HcMaxDHWLoad;

  // --- Burner hours as a register (50 22), read only, at the user level "service" ---
  // A second path to the burner hours Counters reads from EEPROM (0x1e9): register 0x022a, the
  // panel's i43, answered the same bytes as the EEPROM on the first test boiler (register survey
  // of 2026-11-19, evidence register-survey-findings and automat-statistics-inventory). Only a
  // client granted the level sees it; Counters stays the public path.
  /** burner hours (info value i43) by register 0x022a; Counters BurnerHours */
  @auth("service")
  @ext(0xde, 0x2a, 0x02)
  @Ebus.example("value 20197", "50 22 de 2a 02", "e5 4e")
  model BurnerHoursRegister is CrcRead<hours>;

  /** burner hours at the last service, EEPROM 0x305 to 0x306 */
  @Ebus.example("firstbyte 0, value 19751", "50 00 a5 06 03 12 05", "00 4d 27")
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

  // Second path to the hot-water setpoint of the heat demand, which ebusd receives and cannot ask for.
  /** hot-water setpoint in force of the boiler automat, RAM 0x6f; PowerDemand DHWSetTemp */
  @auth("service")
  model AutomatDHWSetpoint is Wolf.BcAutomatDHWSetpoint;
}
