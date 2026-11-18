# Permission denial confirmation

tccd can deny Accessibility to an app whose grant is intact, for as long as tccd itself is out of file
descriptors (measured at login on macOS 27: five seconds). A denial therefore counts only after it has
lasted six seconds, re-read every two seconds. Until then AltTab keeps running, and at launch it holds
back the permissions window when the Accessibility list already has an entry for AltTab. A grant read
at any point ends the wait. Extra reads triggered by other apps' permission changes do not shorten the
six seconds.

## Test scenarios

- **testAGrantIsAnAnswer:** a granted read needs no confirmation.
- **testADenialIsRecheckedUntilTheWindowEnds:** a denial is re-read every two seconds, the last re-read
  lands on the end of the six seconds, and the denial is confirmed there.
- **testExtraReadsDoNotShortenTheWindow:** many reads inside the six seconds never confirm.
- **testAGrantInBetweenStartsANewWindow:** a grant resets the wait; a later denial starts from zero.
- **testAConfirmedDenialStaysConfirmed:** once confirmed, later denied reads stay confirmed.
