import { type CSSProperties, useState } from 'react';
import { Input } from 'tgui-core/components';
import { classes } from 'tgui-core/react';
import { createSearch } from 'tgui-core/string';

import { useBackend } from '../backend';
import { Window } from '../layouts';
import { INK_SOFT, ParchmentPage } from './common/parchment';
import {
  DepartmentEnum,
  type DepartmentFlag,
  departmentFromFlag,
} from './PreferencesMenu/constant_data';
import { DepartmentTitle } from './PreferencesMenu/tabs/CharacterCreator/subtabs/Class';

type Actor = { id: string; name: string; rank: string };

export type ActorCategoryData = {
  name: string;
  department: DepartmentFlag | null;
  actors: Actor[];
};

type Data = { categories: ActorCategoryData[] };

export const ROSTER_COLUMNS = [
  [
    DepartmentEnum.NOBLEMEN,
    DepartmentEnum.COURTIERS,
    DepartmentEnum.RETINUE,
    DepartmentEnum.NONE,
  ],
  [
    DepartmentEnum.GARRISON,
    DepartmentEnum.CHURCHMEN,
    DepartmentEnum.INQUISITION,
  ],
  [DepartmentEnum.BURGHERS, DepartmentEnum.ATC, DepartmentEnum.PEASANTS],
  [
    DepartmentEnum.SIDEFOLK,
    DepartmentEnum.WANDERERS,
    DepartmentEnum.ANTAGONIST,
  ],
];

export const rosterGridStyle: CSSProperties = {
  display: 'grid',
  flex: 1,
  gridTemplateColumns: 'repeat(4, minmax(0, 1fr))',
  alignItems: 'start',
  gap: '0 8px',
  padding: '8px',
};

export const ActorsManifest = () => {
  const { categories } = useBackend<Data>().data;

  return (
    <Window title="This Story's Actors" width={960} height={700}>
      <Window.Content>
        <ParchmentPage style={{ height: '100%', padding: '10px 14px 12px' }}>
          <ActorsList categories={categories} />
        </ParchmentPage>
      </Window.Content>
    </Window>
  );
};

export const ActorsList = (props: {
  categories: ActorCategoryData[];
  title?: string;
}) => {
  const { categories, title } = props;
  const [query, setQuery] = useState('');
  const matches = createSearch(
    query,
    (actor: Actor) => `${actor.name} ${actor.rank}`,
  );
  const shown = categories
    .map((category) => ({
      ...category,
      actors: category.actors.filter(matches),
    }))
    .filter((category) => !query || category.actors.length);

  return (
    <div
      className="Parchment__Sheet Parchment__Sheet--list"
      style={{ flex: 1, minWidth: 0, minHeight: 0 }}
    >
      {!!title && <div className="Parchment__Header">{title}</div>}
      <div style={{ flexShrink: 0, padding: '8px 8px 0' }}>
        <Input
          autoFocus={!title}
          fluid
          placeholder="Search..."
          value={query}
          onChange={setQuery}
        />
      </div>
      <div className="Parchment__Scroll" style={rosterGridStyle}>
        {ROSTER_COLUMNS.map((column) => (
          <div key={column[0]}>
            {column.flatMap((dept) =>
              shown
                .filter(
                  ({ department }) => departmentFromFlag(department) === dept,
                )
                .map((category) => (
                  <ActorCategory key={category.name} category={category} />
                )),
            )}
          </div>
        ))}
      </div>
    </div>
  );
};

const ActorCategory = (props: { category: ActorCategoryData }) => {
  const { name, department, actors } = props.category;

  return (
    <div style={{ marginBottom: '8px' }}>
      <div className="Parchment__Header" style={{ padding: '2px 8px' }}>
        <span style={{ opacity: actors.length ? 1 : 0.55 }}>
          <DepartmentTitle dept={departmentFromFlag(department)} label={name} />{' '}
          ({actors.length})
        </span>
      </div>
      {actors.map((actor, i) => (
        <div
          key={actor.id}
          className={classes([i % 2 === 0 && 'Parchment__Row--odd'])}
          style={{
            display: 'flex',
            flexWrap: 'wrap',
            gap: '0 10px',
            padding: '2px 8px',
          }}
        >
          <b
            style={{
              flex: '1 0 auto',
              maxWidth: '100%',
              overflowWrap: 'anywhere',
            }}
          >
            {actor.name}
          </b>
          <span
            style={{ marginLeft: 'auto', color: INK_SOFT, textAlign: 'right' }}
          >
            {actor.rank}
          </span>
        </div>
      ))}
    </div>
  );
};
