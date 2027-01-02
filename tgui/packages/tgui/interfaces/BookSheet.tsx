import { useEffect, useMemo, useRef, useState } from 'react';
import { classes } from 'tgui-core/react';
import { decodeHtmlEntities } from 'tgui-core/string';

import { useBackend } from '../backend';
import { dragStartHandler, resizeStartHandler } from '../drag';
import { suspendStart } from '../events/handlers/suspense';
import { Window } from '../layouts';
import { sanitizeHTML } from '../sanitize';

type Data = { title: string; pages: string[] };

const FOLD = 72;

export const BookSheet = () => {
  const { act, data } = useBackend<Data>();
  const { title, pages } = data;
  const leavesRef = useRef<HTMLDivElement>(null);
  const [turn, setTurn] = useState(0);
  const [turns, setTurns] = useState(1);

  const body = useMemo(
    () =>
      pages.map((page, index) => (
        <div
          key={index}
          className={classes([
            'PaperSheet__Text BookSheet__Text',
            !/<(p|br)\b/i.test(page) && 'BookSheet__Text--plain',
          ])}
          dangerouslySetInnerHTML={{ __html: sanitizeHTML(page) }}
        />
      )),
    [pages],
  );

  useEffect(() => {
    const leaves = leavesRef.current;
    if (!leaves) {
      return;
    }
    const layOut = () => {
      const step = leaves.clientWidth + FOLD;
      const count = Math.max(
        1,
        Math.ceil((leaves.scrollWidth + FOLD - 4) / step),
      );
      setTurns(count);
      leaves.style.transform = `translateX(${-Math.min(turn, count - 1) * step}px)`;
    };
    layOut();
    const observer = new ResizeObserver(layOut);
    observer.observe(leaves);
    document.fonts.ready.then(layOut);
    return () => observer.disconnect();
  }, [body, turn]);

  const shown = Math.min(turn, turns - 1);
  const turnTo = (next: number) => {
    setTurn(next);
    act('turn');
  };

  return (
    <Window className="PaperSheet__Window" width={1000} height={700} chromeless>
      <Window.Content fitted>
        <div className="PaperSheet">
          <div className="Parchment__Paper PaperSheet__Page BookSheet">
            <div
              className="PaperSheet__Top BookSheet__Top"
              onMouseDown={dragStartHandler}
            >
              <span className="BookSheet__Title">
                {decodeHtmlEntities(title)}
              </span>
              <button
                type="button"
                className="PaperSheet__Close"
                aria-label="Close"
                onMouseDown={(event) => event.stopPropagation()}
                onClick={() => suspendStart()}
              >
                ×
              </button>
            </div>
            <div className="BookSheet__Spread">
              <div ref={leavesRef} className="BookSheet__Leaves">
                {body}
              </div>
            </div>
            <div className="BookSheet__Foot">
              <button
                type="button"
                className="BookSheet__Turn"
                data-sfx="none"
                disabled={!shown}
                onClick={() => turnTo(shown - 1)}
              >
                ‹ Previous
              </button>
              <span>{shown * 2 + 1}</span>
              <span>{shown * 2 + 2}</span>
              <button
                type="button"
                className="BookSheet__Turn"
                data-sfx="none"
                disabled={shown >= turns - 1}
                onClick={() => turnTo(shown + 1)}
              >
                Next ›
              </button>
            </div>
          </div>
        </div>
        <div
          className="Window__resizeHandle__se"
          onMouseDown={resizeStartHandler(1, 1) as any}
        />
      </Window.Content>
    </Window>
  );
};
