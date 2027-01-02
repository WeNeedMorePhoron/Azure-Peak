import type { CSSProperties } from 'react';
import type { BooleanLike } from 'tgui-core/react';
import { decodeHtmlEntities } from 'tgui-core/string';

import { useBackend } from '../backend';
import { Window } from '../layouts';
import {
  INK_FAINT,
  ParchmentPage,
  SEAL_RED,
  tintedInk,
} from './common/parchment';

type Armor = {
  zone: string;
  layers: number;
  blunt: number;
  slash: number;
  stab: number;
  piercing: number;
};

type Data = {
  stats: { name: string; value: string }[];
  feels_off: BooleanLike;
  clueless: BooleanLike;
  wearing_nothing: BooleanLike;
  exposed: string[];
  armor: Armor[];
  skills: { name: string; report: string }[];
};

const DOTS = 4;
const TIER_COLORS = [
  '#808080',
  '#c0a739',
  '#e3e63c',
  '#1a9c00',
  '#339dff',
  '#c757af',
];

const sheetStyle: CSSProperties = { minHeight: 0, maxHeight: '100%' };
const armorRowStyle: CSSProperties = {
  display: 'grid',
  gridTemplateColumns: 'minmax(0, 1.6fr) repeat(5, minmax(0, 1fr))',
  gap: '6px',
  padding: '3px 12px',
};
const noteStyle: CSSProperties = { padding: '10px 12px', textAlign: 'center' };

export const Assessment = () => {
  const { stats, feels_off, skills } = useBackend<Data>().data;

  return (
    <Window width={1000} height={600}>
      <Window.Content>
        <ParchmentPage
          style={{
            height: '100%',
            padding: '10px',
            display: 'flex',
            flexDirection: 'row',
            alignItems: 'flex-start',
            gap: '8px',
          }}
        >
          {!!stats.length && (
            <div
              className="Parchment__Sheet Parchment__Sheet--list"
              style={{ ...sheetStyle, flex: '0 0 140px' }}
            >
              <div className="Parchment__Header">Stats</div>
              <div className="Parchment__Rows">
                {stats.map(({ name, value }) => (
                  <div
                    key={name}
                    style={{
                      display: 'flex',
                      justifyContent: 'space-between',
                      padding: '3px 12px',
                    }}
                  >
                    <span>{name}</span>
                    <b>{value}</b>
                  </div>
                ))}
              </div>
              {!!feels_off && (
                <div style={noteStyle}>Something feels off...</div>
              )}
            </div>
          )}
          <div
            className="Parchment__Sheet Parchment__Sheet--list"
            style={{ ...sheetStyle, flex: 1, minWidth: 0 }}
          >
            <div className="Parchment__Header">Body</div>
            <div className="Parchment__Scroll">
              <ArmorTable />
            </div>
          </div>
          {!!skills.length && (
            <div
              className="Parchment__Sheet Parchment__Sheet--list"
              style={{ ...sheetStyle, flex: '0 0 270px' }}
            >
              <div className="Parchment__Header">Skills</div>
              <div className="Parchment__Scroll Parchment__Rows">
                {skills.map(({ name, report }, index) => (
                  <div key={index} style={{ padding: '4px 12px' }}>
                    <b>{name}</b>
                    <SkillReport report={report} />
                  </div>
                ))}
              </div>
            </div>
          )}
        </ParchmentPage>
      </Window.Content>
    </Window>
  );
};

const ArmorTable = () => {
  const { clueless, wearing_nothing, exposed, armor } = useBackend<Data>().data;

  if (wearing_nothing) {
    return <div style={noteStyle}>They&apos;re wearing nothing.</div>;
  }
  if (clueless) {
    return <div style={noteStyle}>I don&apos;t know! Just hit them!</div>;
  }
  return (
    <>
      <div style={{ ...armorRowStyle, fontWeight: 'bold' }}>
        <span>Name</span>
        <span>Layers</span>
        <span>Blunt</span>
        <span>Slash</span>
        <span>Stab</span>
        <span>Pierce</span>
      </div>
      <div className="Parchment__Rows">
        {exposed.map((zone) => (
          <div key={zone} style={armorRowStyle}>
            <b>{zone}</b>
            <b style={{ gridColumn: 'span 5', color: SEAL_RED }}>EXPOSED!</b>
          </div>
        ))}
        {armor.map((row) => (
          <div key={row.zone} style={armorRowStyle}>
            <b>{row.zone}</b>
            <b>{row.layers}</b>
            <Rating tier={row.blunt} />
            <Rating tier={row.slash} />
            <Rating tier={row.stab} />
            <Rating tier={row.piercing} />
          </div>
        ))}
      </div>
    </>
  );
};

const Rating = (props: { tier: number }) => {
  const filled = Math.min(props.tier, DOTS);
  const color = TIER_COLORS[props.tier] ?? TIER_COLORS[0];

  return (
    <span style={{ color: tintedInk(color), whiteSpace: 'nowrap' }}>
      {'●'.repeat(filled)}
      <span style={{ color: INK_FAINT }}>{'○'.repeat(DOTS - filled)}</span>
    </span>
  );
};

const SkillReport = (props: { report: string }) => {
  const color = props.report.match(/#[0-9a-f]{6}/i)?.[0];

  return (
    <div style={{ color: color && tintedInk(color) }}>
      {decodeHtmlEntities(props.report.replace(/<[^>]*>/g, ''))}
    </div>
  );
};
