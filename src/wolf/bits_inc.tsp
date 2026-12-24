import "@ebusd/ebus-typespec";

// A bit range the library does not have yet: to be moved to its types.tsp, next to BI0_5, and
// this file removed, with the next build of the library.
namespace Ebus.Num;

/** 5 bits starting from bit 3. */
@Internal.maxBits(5)
scalar BI3_5 extends uint8;
