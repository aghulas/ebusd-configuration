import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";
import "./hypotheses_inc.tsp";
import "./room_inc.tsp";

using Ebus;
using Ebus.Num;

namespace Wolf;

@zz(0x75) // room unit of heating circuit #2 (FS)
namespace fs2 {
  /** parts shared by the room units */
  union _includes {
    Room_circuit_inc,
    Room_changeover_inc,
    Room_read_inc,
    Room_inc,
    Room_plain_inc,
    Room_write_inc,
    Room_loading_write_inc,
  }

  /** parts of a remote control WCM-FB, which answers hardware 0 */
  union remotecontrol {
    @condition(Id.Id.hw, "0")
    reads: Room_fb_inc,
  }

  // Heat demand, passive: sent by this room unit (QQ 0x70, its master address) to master
  // 0xf1, whose slave address has no file of its own. 0xf1 is the cascade manager on the
  // installation this was established on; a single boiler without one is reported to have
  // the same master.

  /** heat demand of the room unit, sent to master 0xf1 (the cascade manager where one is fitted) */
  @passive
  @qq(0x70)
  @zz(0xf1)
  @Ebus.example(
    "status 85, heatdemandtemp 7.0, modulation -, dhwsettemp -",
    "05 07 55 ff 70 00 00 80 ff ff ff"
  )
  model PowerDemand is Wolf.PowerDemand;

  // The day, setpoint, circulation and circulation time of the legionella protection, its solar recovery, the dates of summer time
  // and the delay WTC are one value with the room unit at 35 as well (evidence write-tests-2-2026-12-27): no write line here,
  // written through 35.w.fs1. So are the function of the input H1 (evidence write-tests-3-2026-12-27) and the start time of the
  // legionella protection, written at 35 only (evidence client-writes-2026-12-28), and the switch-on advance, the reduced and the maximum hot-water
  // temperature, the reduced operation and the hot-water differential (evidence write-tests-4-2026-12-28). DHWLoadingPriority and
  // HeatingCircuitType are not: 35 and 75 each keep their own.

  // Read only here: on the test installation this address answers the setback and the frost
  // protection setpoints from the store of the room unit at 35 (one room unit addressed for
  // circuits 1 and 2): a write to 35 was read here within 3 s with no telegram in between.
  // Written through 35.w.fs1.

  /** setback room temperature setpoint, read only: seen to be the setpoint of room unit 1, written through 35.w.fs1 */
  @ext(0x58, 0x08, 0x00)
  @Ebus.example("value 13.5", "50 22 58 08 00", "87 00")
  model RoomSetbackTemp is CrcRead<otemp10>;

  /** room temperature setpoint of the frost protection, read only: seen to be the setpoint of room unit 1, written through 35.w.fs1 */
  @ext(0x96, 0x14, 0x0a)
  @inherit(crcr)
  @Ebus.example("value 7.5", "50 22 96 14 0a", "4b 00")
  model RoomFrostProtectionTemp {
    @minValue(4)
    @maxValue(16)
    @step(0.5)
    value: otemp10;
  }

  /** switch-on advance, in minutes, 0 = off */
  model SwitchOnAdvance is Wolf.SwitchOnAdvance;

  // Weekly heating programs, read side only: three switch-time slots per weekday.

  // Heating program 1. On the test installation this address answers it from the store of the
  // room unit at 35: a slot written there was read here within 3 s, both ways, with nothing on
  // the bus between, and a slot written here was acknowledged and not kept. Written through
  // 35.w.fs1.

  /** heating program 1, Monday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "totime 18:00, toenabled Enabled, fromtime 06:30, fromenabled Enabled",
    "50 22 a4 10 14",
    "48 1a"
  )
  model HCProgram1Mon1 is Wolf.HCProgram1Mon1;

  /** heating program 1, Monday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Mon2 is Wolf.HCProgram1Mon2;

  /** heating program 1, Monday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Mon3 is Wolf.HCProgram1Mon3;

  /** heating program 1, Tuesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "totime 22:30, toenabled Enabled, fromtime 06:30, fromenabled Enabled",
    "50 22 28 20 14",
    "5a 1a"
  )
  model HCProgram1Tue1 is Wolf.HCProgram1Tue1;

  /** heating program 1, Tuesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Tue2 is Wolf.HCProgram1Tue2;

  /** heating program 1, Tuesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Tue3 is Wolf.HCProgram1Tue3;

  /** heating program 1, Wednesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "toenabled Disabled, fromenabled Disabled",
    "50 22 98 30 14",
    "80 80"
  )
  model HCProgram1Wed1 is Wolf.HCProgram1Wed1;

  /** heating program 1, Wednesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Wed2 is Wolf.HCProgram1Wed2;

  /** heating program 1, Wednesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Wed3 is Wolf.HCProgram1Wed3;

  /** heating program 1, Thursday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "totime 18:00, toenabled Enabled, fromtime 06:30, fromenabled Enabled",
    "50 22 6c 40 14",
    "48 1a"
  )
  model HCProgram1Thu1 is Wolf.HCProgram1Thu1;

  /** heating program 1, Thursday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Thu2 is Wolf.HCProgram1Thu2;

  /** heating program 1, Thursday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Thu3 is Wolf.HCProgram1Thu3;

  /** heating program 1, Friday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "totime 18:00, toenabled Enabled, fromtime 06:30, fromenabled Enabled",
    "50 22 dc 50 14",
    "48 1a"
  )
  model HCProgram1Fri1 is Wolf.HCProgram1Fri1;

  /** heating program 1, Friday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Fri2 is Wolf.HCProgram1Fri2;

  /** heating program 1, Friday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Fri3 is Wolf.HCProgram1Fri3;

  /** heating program 1, Saturday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "toenabled Disabled, fromenabled Disabled",
    "50 22 50 60 14",
    "80 80"
  )
  model HCProgram1Sat1 is Wolf.HCProgram1Sat1;

  /** heating program 1, Saturday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Sat2 is Wolf.HCProgram1Sat2;

  /** heating program 1, Saturday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Sat3 is Wolf.HCProgram1Sat3;

  /** heating program 1, Sunday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "toenabled Disabled, fromenabled Disabled",
    "50 22 e0 70 14",
    "80 80"
  )
  model HCProgram1Sun1 is Wolf.HCProgram1Sun1;

  /** heating program 1, Sunday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Sun2 is Wolf.HCProgram1Sun2;

  /** heating program 1, Sunday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram1Sun3 is Wolf.HCProgram1Sun3;

  // Heating program 2. Answered from the store of the room unit at 35, like heating program 1: a
  // slot written to 35 was read here within 3 s, and a slot written here was acknowledged and not
  // kept (evidence/room-units-shared-store.md, section 4). Read only here, written through
  // 35.w.fs1.

  /** heating program 2, Monday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Mon1 is Wolf.HCProgram2Mon1;

  /** heating program 2, Monday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Mon2 is Wolf.HCProgram2Mon2;

  /** heating program 2, Monday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Mon3 is Wolf.HCProgram2Mon3;

  /** heating program 2, Tuesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Tue1 is Wolf.HCProgram2Tue1;

  /** heating program 2, Tuesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Tue2 is Wolf.HCProgram2Tue2;

  /** heating program 2, Tuesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Tue3 is Wolf.HCProgram2Tue3;

  /** heating program 2, Wednesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Wed1 is Wolf.HCProgram2Wed1;

  /** heating program 2, Wednesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Wed2 is Wolf.HCProgram2Wed2;

  /** heating program 2, Wednesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Wed3 is Wolf.HCProgram2Wed3;

  /** heating program 2, Thursday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Thu1 is Wolf.HCProgram2Thu1;

  /** heating program 2, Thursday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Thu2 is Wolf.HCProgram2Thu2;

  /** heating program 2, Thursday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Thu3 is Wolf.HCProgram2Thu3;

  /** heating program 2, Friday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Fri1 is Wolf.HCProgram2Fri1;

  /** heating program 2, Friday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Fri2 is Wolf.HCProgram2Fri2;

  /** heating program 2, Friday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Fri3 is Wolf.HCProgram2Fri3;

  /** heating program 2, Saturday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Sat1 is Wolf.HCProgram2Sat1;

  /** heating program 2, Saturday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Sat2 is Wolf.HCProgram2Sat2;

  /** heating program 2, Saturday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Sat3 is Wolf.HCProgram2Sat3;

  /** heating program 2, Sunday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Sun1 is Wolf.HCProgram2Sun1;

  /** heating program 2, Sunday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Sun2 is Wolf.HCProgram2Sun2;

  /** heating program 2, Sunday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram2Sun3 is Wolf.HCProgram2Sun3;

  // Heating program 3. Answered from the store of the room unit at 35, like heating programs 1
  // and 2: a slot written to 35 was read here within 3 s on 2026-11-22
  // (evidence/room-units-shared-store.md). Read only here, written through 35.w.fs1.

  /** heating program 3, Monday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Mon1 is Wolf.HCProgram3Mon1;

  /** heating program 3, Monday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Mon2 is Wolf.HCProgram3Mon2;

  /** heating program 3, Monday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Mon3 is Wolf.HCProgram3Mon3;

  /** heating program 3, Tuesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Tue1 is Wolf.HCProgram3Tue1;

  /** heating program 3, Tuesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Tue2 is Wolf.HCProgram3Tue2;

  /** heating program 3, Tuesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Tue3 is Wolf.HCProgram3Tue3;

  /** heating program 3, Wednesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Wed1 is Wolf.HCProgram3Wed1;

  /** heating program 3, Wednesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Wed2 is Wolf.HCProgram3Wed2;

  /** heating program 3, Wednesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Wed3 is Wolf.HCProgram3Wed3;

  /** heating program 3, Thursday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Thu1 is Wolf.HCProgram3Thu1;

  /** heating program 3, Thursday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Thu2 is Wolf.HCProgram3Thu2;

  /** heating program 3, Thursday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Thu3 is Wolf.HCProgram3Thu3;

  /** heating program 3, Friday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Fri1 is Wolf.HCProgram3Fri1;

  /** heating program 3, Friday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Fri2 is Wolf.HCProgram3Fri2;

  /** heating program 3, Friday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Fri3 is Wolf.HCProgram3Fri3;

  /** heating program 3, Saturday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Sat1 is Wolf.HCProgram3Sat1;

  /** heating program 3, Saturday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Sat2 is Wolf.HCProgram3Sat2;

  /** heating program 3, Saturday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Sat3 is Wolf.HCProgram3Sat3;

  /** heating program 3, Sunday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Sun1 is Wolf.HCProgram3Sun1;

  /** heating program 3, Sunday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Sun2 is Wolf.HCProgram3Sun2;

  /** heating program 3, Sunday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model HCProgram3Sun3 is Wolf.HCProgram3Sun3;

  // Weekly hot-water and circulation programs as stored by the room unit, read side only. Both
  // are answered from the store of the room unit at 35 (shown shared on 2026-11-20,
  // evidence/room-units-shared-store.md, section 4): read only here, written through 35.w.fs1.

  // Hot-water program, as stored in the room unit. Where a system manager prepares the hot
  // water, the program of the manager is the one applied (see 50.w.em1), not this one.

  /** hot-water program stored in the room unit, Monday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "totime 21:00, toenabled Enabled, fromtime 05:00, fromenabled Enabled",
    "50 22 a7 10 17",
    "54 14"
  )
  model DHWProgramMon1 is Wolf.DHWProgramMon1;

  /** hot-water program stored in the room unit, Monday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramMon2 is Wolf.DHWProgramMon2;

  /** hot-water program stored in the room unit, Monday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramMon3 is Wolf.DHWProgramMon3;

  /** hot-water program stored in the room unit, Tuesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "totime 21:00, toenabled Enabled, fromtime 05:00, fromenabled Enabled",
    "50 22 2b 20 17",
    "54 14"
  )
  model DHWProgramTue1 is Wolf.DHWProgramTue1;

  /** hot-water program stored in the room unit, Tuesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramTue2 is Wolf.DHWProgramTue2;

  /** hot-water program stored in the room unit, Tuesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramTue3 is Wolf.DHWProgramTue3;

  /** hot-water program stored in the room unit, Wednesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "totime 21:00, toenabled Enabled, fromtime 05:00, fromenabled Enabled",
    "50 22 9b 30 17",
    "54 14"
  )
  model DHWProgramWed1 is Wolf.DHWProgramWed1;

  /** hot-water program stored in the room unit, Wednesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramWed2 is Wolf.DHWProgramWed2;

  /** hot-water program stored in the room unit, Wednesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramWed3 is Wolf.DHWProgramWed3;

  /** hot-water program stored in the room unit, Thursday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "totime 21:00, toenabled Enabled, fromtime 05:00, fromenabled Enabled",
    "50 22 6f 40 17",
    "54 14"
  )
  model DHWProgramThu1 is Wolf.DHWProgramThu1;

  /** hot-water program stored in the room unit, Thursday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramThu2 is Wolf.DHWProgramThu2;

  /** hot-water program stored in the room unit, Thursday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramThu3 is Wolf.DHWProgramThu3;

  /** hot-water program stored in the room unit, Friday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "totime 21:00, toenabled Enabled, fromtime 05:00, fromenabled Enabled",
    "50 22 df 50 17",
    "54 14"
  )
  model DHWProgramFri1 is Wolf.DHWProgramFri1;

  /** hot-water program stored in the room unit, Friday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramFri2 is Wolf.DHWProgramFri2;

  /** hot-water program stored in the room unit, Friday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramFri3 is Wolf.DHWProgramFri3;

  /** hot-water program stored in the room unit, Saturday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "totime 22:00, toenabled Enabled, fromtime 06:00, fromenabled Enabled",
    "50 22 53 60 17",
    "58 18"
  )
  model DHWProgramSat1 is Wolf.DHWProgramSat1;

  /** hot-water program stored in the room unit, Saturday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramSat2 is Wolf.DHWProgramSat2;

  /** hot-water program stored in the room unit, Saturday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramSat3 is Wolf.DHWProgramSat3;

  /** hot-water program stored in the room unit, Sunday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "totime 22:00, toenabled Enabled, fromtime 06:00, fromenabled Enabled",
    "50 22 e3 70 17",
    "58 18"
  )
  model DHWProgramSun1 is Wolf.DHWProgramSun1;

  /** hot-water program stored in the room unit, Sunday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramSun2 is Wolf.DHWProgramSun2;

  /** hot-water program stored in the room unit, Sunday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model DHWProgramSun3 is Wolf.DHWProgramSun3;

  // Circulation program, as stored in the room unit; see the note on the hot-water program. Shared
  // with 35 the same way: read only here, written through 35.w.fs1.

  /** circulation program stored in the room unit, Monday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "totime 07:00, toenabled Enabled, fromtime 06:00, fromenabled Enabled",
    "50 22 aa 10 1a",
    "1c 18"
  )
  model CircProgramMon1 is Wolf.CircProgramMon1;

  /** circulation program stored in the room unit, Monday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramMon2 is Wolf.CircProgramMon2;

  /** circulation program stored in the room unit, Monday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramMon3 is Wolf.CircProgramMon3;

  /** circulation program stored in the room unit, Tuesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "totime 07:00, toenabled Enabled, fromtime 06:00, fromenabled Enabled",
    "50 22 26 20 1a",
    "1c 18"
  )
  model CircProgramTue1 is Wolf.CircProgramTue1;

  /** circulation program stored in the room unit, Tuesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramTue2 is Wolf.CircProgramTue2;

  /** circulation program stored in the room unit, Tuesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramTue3 is Wolf.CircProgramTue3;

  /** circulation program stored in the room unit, Wednesday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "totime 07:00, toenabled Enabled, fromtime 06:00, fromenabled Enabled",
    "50 22 96 30 1a",
    "1c 18"
  )
  model CircProgramWed1 is Wolf.CircProgramWed1;

  /** circulation program stored in the room unit, Wednesday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramWed2 is Wolf.CircProgramWed2;

  /** circulation program stored in the room unit, Wednesday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramWed3 is Wolf.CircProgramWed3;

  /** circulation program stored in the room unit, Thursday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "totime 07:00, toenabled Enabled, fromtime 06:00, fromenabled Enabled",
    "50 22 62 40 1a",
    "1c 18"
  )
  model CircProgramThu1 is Wolf.CircProgramThu1;

  /** circulation program stored in the room unit, Thursday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramThu2 is Wolf.CircProgramThu2;

  /** circulation program stored in the room unit, Thursday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramThu3 is Wolf.CircProgramThu3;

  /** circulation program stored in the room unit, Friday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "totime 07:00, toenabled Enabled, fromtime 06:00, fromenabled Enabled",
    "50 22 d2 50 1a",
    "1c 18"
  )
  model CircProgramFri1 is Wolf.CircProgramFri1;

  /** circulation program stored in the room unit, Friday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramFri2 is Wolf.CircProgramFri2;

  /** circulation program stored in the room unit, Friday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramFri3 is Wolf.CircProgramFri3;

  /** circulation program stored in the room unit, Saturday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "totime 08:00, toenabled Enabled, fromtime 07:00, fromenabled Enabled",
    "50 22 5e 60 1a",
    "20 1c"
  )
  model CircProgramSat1 is Wolf.CircProgramSat1;

  /** circulation program stored in the room unit, Saturday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramSat2 is Wolf.CircProgramSat2;

  /** circulation program stored in the room unit, Saturday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramSat3 is Wolf.CircProgramSat3;

  /** circulation program stored in the room unit, Sunday slot 1, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  @Ebus.example(
    "totime 08:00, toenabled Enabled, fromtime 07:00, fromenabled Enabled",
    "50 22 ee 70 1a",
    "20 1c"
  )
  model CircProgramSun1 is Wolf.CircProgramSun1;

  /** circulation program stored in the room unit, Sunday slot 2, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramSun2 is Wolf.CircProgramSun2;

  /** circulation program stored in the room unit, Sunday slot 3, read only: seen to be the slot of room unit 1, written through 35.w.fs1 */
  model CircProgramSun3 is Wolf.CircProgramSun3;

  // Read only, from the vendor service tool's screens (evidence ebusd-test-session-2026-12-18).

  /** level outside the heating times: frost protection or setback */
  model ReducedOperation is Wolf.ReducedOperation;
}
