import { useState } from 'react';
import { Input } from 'tgui-core/components';
import { createSearch, decodeHtmlEntities } from 'tgui-core/string';

import { useBackend } from '../backend';
import { Window } from '../layouts';
import { ParchmentPage } from './common/parchment';

type Data = { round_id: string; players: string[] };

export const PlayerList = () => {
  const { round_id, players } = useBackend<Data>().data;
  const [query, setQuery] = useState('');
  const matches = createSearch(query, (line: string) => line);

  return (
    <Window width={500} height={600}>
      <Window.Content>
        <ParchmentPage style={{ height: '100%', padding: '10px' }}>
          <Input
            autoFocus
            fluid
            placeholder="Search..."
            value={query}
            onChange={setQuery}
          />
          <div
            className="Parchment__Sheet Parchment__Sheet--list"
            style={{ flex: 1, minHeight: 0, marginTop: '8px' }}
          >
            <div className="Parchment__Header">Round ID: {round_id}</div>
            <div className="Parchment__Scroll Parchment__Rows">
              {players
                .map(decodeHtmlEntities)
                .filter(matches)
                .map((line, index) => (
                  <div
                    key={index}
                    style={{ padding: '3px 12px', overflowWrap: 'anywhere' }}
                  >
                    {line}
                  </div>
                ))}
            </div>
          </div>
        </ParchmentPage>
      </Window.Content>
    </Window>
  );
};
