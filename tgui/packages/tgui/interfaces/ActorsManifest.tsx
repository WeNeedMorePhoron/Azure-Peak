import { useState } from 'react';
import { Input } from 'tgui-core/components';
import { classes } from 'tgui-core/react';
import { createSearch } from 'tgui-core/string';

import { useBackend } from '../backend';
import { Window } from '../layouts';
import { INK_SOFT, ParchmentPage } from './common/parchment';
import {
  type DepartmentFlag,
  departmentFromFlag,
} from './PreferencesMenu/constant_data';
import { DepartmentTitle } from './PreferencesMenu/tabs/CharacterCreator/subtabs/Class';

type Actor = { id: string; name: string; rank: string };

type Category = {
  name: string;
  department: DepartmentFlag | null;
  actors: Actor[];
};

type Data = { categories: Category[] };

export const ActorsManifest = () => {
  const { data } = useBackend<Data>();
  const [query, setQuery] = useState('');
  const matches = createSearch(
    query,
    (actor: Actor) => `${actor.name} ${actor.rank}`,
  );
  const categories = data.categories
    .map((category) => ({
      ...category,
      actors: category.actors.filter(matches),
    }))
    .filter((category) => !query || category.actors.length);

  return (
    <Window title="This Story's Actors" width={960} height={700}>
      <Window.Content>
        <ParchmentPage style={{ height: '100%', padding: '10px 14px 12px' }}>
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
            <div className="Parchment__Scroll" style={{ padding: '8px' }}>
              <div style={{ columnCount: 3, columnGap: '8px' }}>
                {categories.map((category) => (
                  <ActorCategory key={category.name} category={category} />
                ))}
              </div>
            </div>
          </div>
        </ParchmentPage>
      </Window.Content>
    </Window>
  );
};

const ActorCategory = (props: { category: Category }) => {
  const { name, department, actors } = props.category;

  return (
    <div style={{ marginBottom: '8px', breakInside: 'avoid' }}>
      <div className="Parchment__Header" style={{ padding: '2px 8px' }}>
<span style={{ opacity: actors.length ? 1 : 0.55 }}><DepartmentTitle dept={departmentFromFlag(department)} label={name} /> ({actors.length})</span>
      </div>
      {actors.map((actor, i) => (
        <div
          key={actor.id}
          className={classes([i % 2 === 0 && 'Parchment__Row--odd'])}
          style={{ display: 'flex', gap: '10px', padding: '2px 8px' }}
        >
          <b style={{ flex: 1, minWidth: 0, overflowWrap: 'anywhere' }}>
            {actor.name}
          </b>
          <span style={{ maxWidth: '55%', color: INK_SOFT, textAlign: 'right' }}>
            {actor.rank}
          </span>
        </div>
      ))}
    </div>
  );
};
