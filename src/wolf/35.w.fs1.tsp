import "@ebusd/ebus-typespec";
import "./_templates.tsp";
import "./wtc_inc.tsp";
import "./hypotheses_inc.tsp";
import "./room_inc.tsp";

using Ebus;
using Ebus.Num;

namespace Wolf;

@zz(0x35) // room unit of heating circuit #1 (FS)
namespace fs1 {
  /** parts shared by the room units */
  union _includes {
    Room_circuit_inc,
    Room_changeover_inc,
    Room_level_inc,
    Room_read_inc,
    Room_inc,
    Room_plain_inc,
    Room_own_inc,
    Room_write_inc,
    Room_own_write_inc,
    Room_setting_write_inc,
    Room_loading_write_inc,
  }

  /** parts of a remote control WCM-FB, which answers hardware 0 */
  union remotecontrol {
    @condition(Id.Id.hw, "0")
    reads: Room_fb_inc,
  }

  // Heat demand, passive: sent by this room unit (QQ 0x30, its master address) to master
  // 0xf1, whose slave address has no file of its own. 0xf1 is the cascade manager on the
  // installation this was established on; a single boiler without one is reported to have
  // the same master.

  /** heat demand of the room unit, sent to master 0xf1 (the cascade manager where one is fitted) */
  @passive
  @qq(0x30)
  @zz(0xf1)
  @Ebus.example(
    "status 85, heatdemandtemp 5.0, modulation -, dhwsettemp -",
    "05 07 55 ff 50 00 00 80 ff ff ff"
  )
  @Ebus.example(
    "gas WTC 45-A, single boiler: the broadcast setpoint reads 31",
    "05 07 bb ff fb 01 00 80 ff ff ff"
  )
  @Ebus.example(
    "no cascade manager, hot-water push: action CirculationOn, dhwsettemp 50.0",
    "05 07 bb 04 1b 03 00 80 ff 64 ff"
  )
  model PowerDemand is Wolf.PowerDemand;

  // Written: -5.0 to 5.0, from the user manual (83277704 p. 29): the vendor form of this unit has no such field on record. The read has no range.
  /** room sensor correction */
  @wcrc(0x09, 0x01)
  @inherit(crcr, crcw)
  @Ebus.example("value -1.7", "50 22 05 09 01", "ef ff")
  model RoomSensorCorrection {
    /** room sensor correction */
    @in(false)
    @unit("K")
    @divisor(10)
    value: SIN;

    /** room sensor correction */
    @out(true)
    @minValue(-5)
    @maxValue(5)
    @unit("K")
    @divisor(10)
    Value: SIN;
  }

  /** floor-drying temperature, 0x8000 when no floor-drying sensor is connected */
  @Ebus.example("value -", "50 22 5e 13 0a", "00 80")
  model FloorDryingTemp is Wolf.FloorDryingTemp;

  /** room-thermostat temperature, 0x8000 when no room thermostat is connected */
  @Ebus.example("value -", "50 22 92 1d 0a", "00 80")
  model RoomThermostatTemp is Wolf.RoomThermostatTemp;

  // Clock of the room unit, read only.

  /** clock of the room unit, day of the week */
  @Ebus.example("value Tuesday", "50 22 61 21 01", "02 00")
  model SystemWeekday is Wolf.UnitSystemWeekday;

  // Written: 0 (off) to 270, from the user manual (83277704 p. 43), in the steps of 5 of the vendor form, whose upper end is not on record.
  /** switch-on advance, in minutes, 0 = off */
  @wcrc(0x72, 0x09)
  @inherit(crcr, crcw)
  model SwitchOnAdvance {
    @in(false)
    value: minutes16;

    @out(true)
    @minValue(0)
    @maxValue(270)
    @step(5)
    Value: minutes16;
  }
}
