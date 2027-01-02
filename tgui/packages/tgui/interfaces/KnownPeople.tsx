import { useState } from 'react';
import { Button, Input } from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';
import { createSearch, decodeHtmlEntities } from 'tgui-core/string';

import { useBackend } from '../backend';
import { Window } from '../layouts';
import { INK_SOFT, ParchmentPage, tintedInk } from './common/parchment';

type Person = {
  name: string;
  color: string;
  job: string;
  gender: string;
  species: string;
  age: string;
  symbols: string | null;
  can_examine: BooleanLike;
  has_rumours: BooleanLike;
};

type Data = { people: Person[] };

export const KnownPeople = () => {
  const { people } = useBackend<Data>().data;
  const [query, setQuery] = useState('');
  const matches = createSearch(
    query,
    (person: Person) => `${person.name} ${person.job} ${person.species}`,
  );

  return (
    <Window width={400} height={520}>
      <Window.Content>
        <ParchmentPage style={{ height: '100%', padding: '10px' }}>
          <Input
            fluid
            placeholder="Search..."
            value={query}
            onChange={setQuery}
          />
          <div
            className="Parchment__Sheet Parchment__Sheet--list"
            style={{ flex: 1, minHeight: 0, marginTop: '8px' }}
          >
            <div className="Parchment__Scroll Parchment__Rows">
              {people.filter(matches).map((person) => (
                <PersonRow key={person.name} person={person} />
              ))}
            </div>
          </div>
        </ParchmentPage>
      </Window.Content>
    </Window>
  );
};

const PersonRow = (props: { person: Person }) => {
  const { act } = useBackend();
  const { person } = props;
  const details = [person.job, person.gender, person.species, person.age];

  return (
    <div
      style={{
        display: 'flex',
        alignItems: 'center',
        gap: '6px',
        padding: '4px 12px',
      }}
    >
      <div style={{ flex: 1, minWidth: 0, overflowWrap: 'anywhere' }}>
        <div>
          {person.symbols}{' '}
          <b style={{ color: tintedInk(person.color) }}>
            {decodeHtmlEntities(person.name)}
          </b>
        </div>
        <div style={{ color: INK_SOFT }}>
          {decodeHtmlEntities(details.filter(Boolean).join(', '))}
        </div>
      </div>
      {!!person.has_rumours && (
        <Button onClick={() => act('rumours', { name: person.name })}>
          Rumours
        </Button>
      )}
      {!!person.can_examine && (
        <Button onClick={() => act('examine', { name: person.name })}>
          Examine
        </Button>
      )}
    </div>
  );
};
