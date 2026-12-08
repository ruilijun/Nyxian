/*
  Smallest possible injected dylib.

  It exists to answer one question: does Nyxian launch with *any* extra dylib
  loaded, or does the crash come from the translation code? It logs one line and
  does nothing else, so if the app still dies at launch with this one the fault
  is in the injection or in the re-signing step, not in the i18n code.
*/

#import <Foundation/Foundation.h>

__attribute__((constructor)) static void NXNoopLoad(void)
{
    NSLog(@"[nyxian-noop] dylib loaded, doing nothing");
}
