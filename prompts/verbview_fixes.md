VerbView has two bugs that manifest at large Dynamic Type sizes, seen in ~/Downloads/bugs.png .

1. "besingen" in the navigation bar is truncated. To fix, just omit the verb from the navigation bar, as in ~/Downloads/conjuguer.png . The verb's infinitive is already prominently featured on the screen.

2. The word "Strong" improperly wraps. I think of that as a chip, though the codebase may use a different term. The fix is to allow chips to take as much horizontal space as they need. ~/Downloads/small.png shows Konjugieren at small Dynamic Type size. It appears that the chip rows are hardcoded to three and two chips. A FlowLayout behavior would be better. Put as many chips on a line as fit, and use as many lines as needed.

As a heads-up, I am traveling on a train that goes through tunnels, and you may lose Internet. If that happens, I'll resume you when Internet is restored.