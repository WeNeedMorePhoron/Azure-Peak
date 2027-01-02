import { useBackend } from '../backend';
import { Window } from '../layouts';
import {
  InkButton,
  ParchmentPage,
  SEAL_GREEN,
  subtitleStyle,
} from './common/parchment';
import { type Note, Notes, verseStyle } from './SpellbladeChant';

type Data = {
  verse: string[];
  abilities: Note[];
  momentum: Note[];
  sidearms: { id: string; name: string }[];
};

export const SpellfistChant = () => {
  const { act, data } = useBackend<Data>();
  const { verse, abilities, momentum, sidearms } = data;

  return (
    <Window
      title="The Way of the Fist"
      width={680}
      height={780}
      canClose={false}
    >
      <Window.Content>
        <ParchmentPage style={{ height: '100%', padding: '10px 14px' }}>
          <div style={{ flex: 1, minHeight: 0, overflowY: 'auto' }}>
            <div style={subtitleStyle}>
              You have 5 minutes to make your choice.
            </div>
            <div style={{ ...verseStyle, marginBottom: '12px' }}>
              {verse.map((line) => (
                <div key={line}>{line}</div>
              ))}
            </div>
            <div className="Parchment__Sheet Parchment__Card">
              <div className="Parchment__Header">Abilities</div>
              <Notes notes={abilities} />
            </div>
            <div className="Parchment__Sheet Parchment__Card">
              <div className="Parchment__Header">Arcyne Momentum</div>
              <Notes notes={momentum} />
            </div>
          </div>
          <div
            style={{
              display: 'flex',
              flex: 'none',
              gap: '10px',
              paddingTop: '8px',
            }}
          >
            {sidearms.map(({ id, name }) => (
              <InkButton
                key={id}
                style={{ flex: 1, padding: '7px 10px', color: SEAL_GREEN }}
                onClick={() => act('choose', { chant: id })}
              >
                {name}
              </InkButton>
            ))}
          </div>
        </ParchmentPage>
      </Window.Content>
    </Window>
  );
};
