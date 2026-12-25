import "@ebusd/ebus-typespec";

// Bit ranges the library does not have yet: to be moved to its types.tsp, next to BI0_5, and
// this file removed, with the next build of the library.
namespace Ebus.Num;

/** 5 bits starting from bit 3. */
@Internal.maxBits(5)
scalar BI3_5 extends uint8;

/** 2 bits starting from bit 0. */
@Internal.maxBits(2)
scalar BI0_2 extends uint8;

/** 6 bits starting from bit 2. */
@Internal.maxBits(6)
scalar BI2_6 extends uint8;

/** 3 bits starting from bit 5. */
@Internal.maxBits(3)
scalar BI5_3 extends uint8;
