import { useState } from 'react';
import { Input } from 'tgui-core/components';
import { createSearch, decodeHtmlEntities } from 'tgui-core/string';

import { useBackend } from '../backend';
import { Window } from '../layouts';
import {
  choiceButtonStyle,
  INK_SOFT,
  InkButton,
  ParchmentPage,
} from './common/parchment';

type Heraldry = { state: string; name: string; image: string };

type Data = {
  shield: string;
  native: Heraldry[];
  generic: Heraldry[];
  blank: string;
  applied: string | null;
};

const pixelated = (size: number) =>
  ({ width: size, height: size, imageRendering: 'pixelated' }) as const;

export const ShieldHeraldry = () => {
  const { act, data } = useBackend<Data>();
  const { native, generic, blank, applied, shield } = data;
  const [picked, setPicked] = useState<string | null>(null);
  const [expanded, setExpanded] = useState(false);
  const selected = picked ?? applied;
  const [query, setQuery] = useState('');
  const matches = createSearch(query, (entry: Heraldry) => entry.name);
  const current = [...native, ...generic].find(
    (entry) => entry.state === selected,
  );

  return (
    <Window
      title="Shield Heraldry"
      width={expanded ? 1240 : 800}
      height={expanded ? 820 : 650}
    >
      <Window.Content>
        <ParchmentPage style={{ height: '100%', padding: '8px' }}>
          <div style={{ display: 'flex', height: '100%', gap: '8px' }}>
            <div
              className="Parchment__Sheet"
              style={{
                flex: '0 0 200px',
                display: 'flex',
                flexDirection: 'column',
              }}
            >
              <div
                className="Parchment__Header"
                style={{ textTransform: 'capitalize' }}
              >
                {decodeHtmlEntities(shield)}
              </div>
              <div style={{ padding: '16px 10px', textAlign: 'center' }}>
                <img
                  src={`data:image/png;base64,${current?.image ?? blank}`}
                  alt=""
                  style={pixelated(160)}
                />
                <div style={{ height: '46px', marginTop: '8px' }}>
                  {current ? (
                    <span style={{ textTransform: 'capitalize' }}>
                      {current.name}
                    </span>
                  ) : (
                    <span style={{ color: INK_SOFT }}>
                      No Heraldry Selected
                    </span>
                  )}
                </div>
                <InkButton
                  disabled={!selected || selected === applied}
                  style={{ width: '100%', padding: '5px', marginBottom: '6px' }}
                  onClick={() => act('apply', { state: selected })}
                >
                  Apply
                </InkButton>
                <InkButton
                  disabled={!applied}
                  style={{ width: '100%', padding: '5px' }}
                  onClick={() => {
                    setPicked(null);
                    act('clear');
                  }}
                >
                  Remove
                </InkButton>
              </div>
            </div>
            <div
              style={{
                flex: 1,
                display: 'flex',
                flexDirection: 'column',
                minWidth: 0,
              }}
            >
              <div style={{ display: 'flex', gap: '8px' }}>
                <div style={{ flex: 1 }}>
                  <Input
                    fluid
                    placeholder="Search..."
                    value={query}
                    onChange={setQuery}
                  />
                </div>
                <InkButton
                  style={{ width: '90px' }}
                  onClick={() => setExpanded(!expanded)}
                >
                  {expanded ? 'Shrink' : 'Expand'}
                </InkButton>
              </div>
              <div
                className="Parchment__Sheet Parchment__Sheet--list"
                style={{ flex: 1, minHeight: 0, marginTop: '8px' }}
              >
                <div className="Parchment__Scroll">
                  <Grid
                    title="This Shield"
                    entries={native.filter(matches)}
                    selected={selected}
                    onPick={setPicked}
                  />
                  <Grid
                    title="Generic Heraldry"
                    entries={generic.filter(matches)}
                    selected={selected}
                    onPick={setPicked}
                  />
                </div>
              </div>
            </div>
          </div>
        </ParchmentPage>
      </Window.Content>
    </Window>
  );
};

const Grid = (props: {
  title: string;
  entries: Heraldry[];
  selected: string | null;
  onPick: (state: string) => void;
}) => {
  const { title, entries, selected, onPick } = props;
  if (!entries.length) {
    return null;
  }

  return (
    <>
      <div className="Parchment__Header">{title}</div>
      <div
        style={{
          display: 'grid',
          gridTemplateColumns: 'repeat(auto-fill, minmax(98px, 1fr))',
          gap: '6px',
          padding: '8px',
        }}
      >
        {entries.map(({ state, name, image }) => (
          <button
            key={state}
            type="button"
            title={name}
            style={{
              ...choiceButtonStyle(state === selected),
              margin: 0,
              padding: '4px',
            }}
            onClick={() => onPick(state)}
          >
            <img
              src={`data:image/png;base64,${image}`}
              alt=""
              style={pixelated(64)}
            />
            <div
              style={{
                overflow: 'hidden',
                textOverflow: 'ellipsis',
                textTransform: 'capitalize',
                whiteSpace: 'nowrap',
              }}
            >
              {name}
            </div>
          </button>
        ))}
      </div>
    </>
  );
};
