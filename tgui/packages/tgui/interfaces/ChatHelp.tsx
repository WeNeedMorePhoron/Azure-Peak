import type { ReactNode } from 'react';

import { Window } from '../layouts';
import { ParchmentPage } from './common/parchment';

type Entry = { term: string; text: ReactNode };

const SECTIONS: { title: string; entries: Entry[] }[] = [
  {
    title: 'Speech Modes (Prefix)',
    entries: [
      { term: 'no prefix', text: 'Normal speech, heard within 7 tiles.' },
      {
        term: '#',
        text: 'Whisper. Quiet speech, only heard within 1 tile. Others can see you whispering.',
      },
      { term: '%', text: 'Singing. Wraps your message in musical notes.' },
    ],
  },
  {
    title: 'Languages',
    entries: [
      {
        term: ',langprefix(text)',
        text: 'This allows you to insert languages partially in your sentences. Can be used with any other languages.',
      },
    ],
  },
  {
    title: 'Custom Emotes',
    entries: [
      {
        term: 'Say',
        text: 'Type your message in the command bar, or use T to open the chat input.',
      },
      {
        term: 'LOOC',
        text: 'Local OOC, heard within 7 tiles. Use Y to open.',
      },
      {
        term: 'Me',
        text: (
          <>
            Custom emote (verb panel or type <b>*your action here</b>). Up to
            2048 characters. Starts with your character&apos;s name unless you
            substitute your name with $n. Default keybind is M.
          </>
        ),
      },
      {
        term: 'Me (big)',
        text: 'Same as Me but allows up to 4096 characters and multi-line input. You can make a custom keybind. Default is ,',
      },
      {
        term: 'Subtle',
        text: (
          <>
            Type <b>@your action here</b>. Can be used for both Me and Me (Big)
            Only seen by nearby targets you select.
          </>
        ),
      },
    ],
  },
  {
    title: 'Text Formatting',
    entries: [
      {
        term: '+text+',
        text: (
          <>
            Makes text <b>bold</b>.
          </>
        ),
      },
      {
        term: '|text|',
        text: (
          <>
            Makes text <i>italic</i>.
          </>
        ),
      },
      {
        term: '_text_',
        text: (
          <>
            Makes text <u>underlined</u>.
          </>
        ),
      },
      {
        term: '$n',
        text: (
          <>
            Places your character&apos;s name where you want it in an emote
            instead of at the start. e.g. <i>With a thud, $n falls over.</i>
          </>
        ),
      },
    ],
  },
  {
    title: 'Tips',
    entries: [
      {
        term: '@',
        text: 'The Subtle emote lets you pick who sees it and from what range.',
      },
      {
        term: 'Verb tabs',
        text: (
          <>
            Emotes are also available in the <b>Emotes</b> and <b>Noises</b>{' '}
            verb tabs.
          </>
        ),
      },
    ],
  },
];

export const ChatHelp = () => (
  <Window width={620} height={760}>
    <Window.Content scrollable>
      <ParchmentPage style={{ padding: '10px' }}>
        {SECTIONS.map(({ title, entries }) => (
          <div
            key={title}
            className="Parchment__Sheet Parchment__Sheet--list"
            style={{ marginBottom: '8px' }}
          >
            <div className="Parchment__Header">{title}</div>
            <div className="Parchment__Rows">
              {entries.map(({ term, text }) => (
                <div
                  key={term}
                  style={{
                    display: 'grid',
                    gridTemplateColumns: '130px minmax(0, 1fr)',
                    gap: '10px',
                    padding: '4px 12px',
                  }}
                >
                  <b>{term}</b>
                  <span>{text}</span>
                </div>
              ))}
            </div>
          </div>
        ))}
      </ParchmentPage>
    </Window.Content>
  </Window>
);
