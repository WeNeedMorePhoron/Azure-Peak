import { useMemo } from 'react';
import { decodeHtmlEntities } from 'tgui-core/string';

import { useBackend } from '../backend';
import { dragStartHandler, resizeStartHandler } from '../drag';
import { suspendStart } from '../events/handlers/suspense';
import { Window } from '../layouts';
import { sanitizeHTML } from '../sanitize';

type Letter = { heading: string; html: string };
type LogEntry = {
  index: number;
  sender: string;
  recipient: string;
  is_package: 0 | 1;
};
type Data = { letters?: Letter[]; log?: LogEntry[]; total?: number };

export const LetterSheet = () => {
  const { act, data } = useBackend<Data>();
  const { letters, log, total } = data;

  const body = useMemo(
    () =>
      letters?.map((letter, index) => (
        <div key={index} className="LetterSheet__Letter">
          <div className="LetterSheet__Heading">
            {decodeHtmlEntities(letter.heading)}
          </div>
          <div
            className="PaperSheet__Text"
            dangerouslySetInnerHTML={{ __html: sanitizeHTML(letter.html) }}
          />
        </div>
      )),
    [letters],
  );

  return (
    <Window
      className="PaperSheet__Window"
      width={log ? 650 : 500}
      height={500}
      chromeless
    >
      <Window.Content fitted>
        <div className="PaperSheet">
          <div className="Parchment__Paper PaperSheet__Page">
            <div className="PaperSheet__Top" onMouseDown={dragStartHandler}>
              {!!log && (
                <span className="LetterSheet__Title">
                  HERMES Archive ({total})
                </span>
              )}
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
            <div className="PaperSheet__Scroll">
              {body}
              {log?.map((entry) => (
                <button
                  key={entry.index}
                  type="button"
                  className="LetterSheet__Entry"
                  onClick={() => act('read', { index: entry.index })}
                >
                  <span>#{entry.index}</span>
                  <span>{decodeHtmlEntities(entry.sender)}</span>
                  <span>{decodeHtmlEntities(entry.recipient)}</span>
                  <span>{entry.is_package ? 'Package' : 'Letter'}</span>
                </button>
              ))}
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
