# Locker and shop motion

Evidence from a 1918 by 1078 desktop recording at 30 fps. Times refer to the recording. Measurements cover visible intervals only.

| Time | Observation | Design check |
| --- | --- | --- |
| 1.50 and 6.70 s | Three actions share a baseline and measure 306 to 308 by 80 pixels. | Keep the action baseline stable when illustration heights vary. |
| 8.80 s | Six small rewards occupy a three by two grid. A seventh spans two rows. | Reserve the large area for the next decision and label ownership explicitly. |
| 23.733 to 23.800 s | Left edge x moved 66, 108, 122. The opposite heading moved 1226, 1184, 1170. Their sums stay at 1292. | Both traveled 56 pixels in opposite directions. This tests paired travel, not whole-screen centering. |
| 76.433 to 76.533 s | The shop heading grew from about 90% through 94% to full size around x 960. | Measure the center separately from scale. These 100 ms describe only the visible finish. |
| 78.40 to 80.20 s | Across 19 samples the heading stayed similar while the body changed. | Retain the tab rail when filtering the catalog. |
| 80.800 to 80.900 s | The heading shrank to about 97% before tracking failed. | Leave the complete exit curve unknown. |

## Transfer test

The RIFT Print variant extends the stable heading idea to a separate preview. Preview Wave, favorite it, switch tabs and remove it. Check whether the same preview instance survives the empty result. This is a proposed check for other stores. The recording alone cannot establish object identity.
