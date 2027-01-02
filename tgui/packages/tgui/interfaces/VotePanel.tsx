import type { ReactNode } from 'react';
import { Tooltip } from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';
import { decodeHtmlEntities } from 'tgui-core/string';

import { useBackend } from '../backend';
import { Window } from '../layouts';
import {
  choiceButtonStyle,
  FONT_LEAD,
  INK_SOFT,
  InkButton,
  LOOSE_INK,
  ParchmentPage,
  SEAL_RED,
  TITLE,
  tintedInk,
} from './common/parchment';
import { useCountdown } from './common/useCountdown';

type Option = {
  index: number;
  name: string;
  votes: number;
  cast: number;
  pool?: string;
  desc?: string;
  details?: string;
  mult?: number;
  threats?: { name: string; count: number }[];
};

type StartRow = {
  id: string;
  name: string;
  allowed: BooleanLike;
  can_start: BooleanLike;
  can_toggle: BooleanLike;
};

type Data = {
  mode: string | null;
  heading: string;
  time_left: number;
  can_vote: BooleanLike;
  needs_ready: BooleanLike;
  is_admin: BooleanLike;
  selected: number | null;
  note: string | null;
  options: Option[];
  pools: { name: string; votes: number }[];
  start: StartRow[];
};

type PoolTheme = {
  border: string;
  background: string;
  title: string;
  meta: string;
};

const POOL_THEMES: Record<string, PoolTheme> = {
  PSYDON: {
    border: '#7f878d',
    background: '#8e9499',
    title: '#1f2428',
    meta: '#2f363b',
  },
  ASCENDANT: {
    border: '#a43c3c',
    background: '#581414',
    title: '#ffd6d6',
    meta: '#f0aaaa',
  },
  TEN: {
    border: '#2b8c87',
    background: '#10464a',
    title: '#d7fffb',
    meta: '#98ddd8',
  },
};

const formatTime = (seconds: number) =>
  `${Math.floor(seconds / 60)}:${String(seconds % 60).padStart(2, '0')}`;

export const VotePanel = () => {
  const { act, data } = useBackend<Data>();
  const { mode, heading, needs_ready, is_admin, note, options } = data;
  const timeLeft = useCountdown(data.time_left, 1000);
  const wide = mode === 'storyteller';

  return (
    <Window
      title="Voting Panel"
      width={wide ? 900 : 420}
      height={wide ? 780 : 420}
    >
      <Window.Content>
        <ParchmentPage style={{ height: '100%', padding: '10px 12px' }}>
          <div
            style={{
              display: 'flex',
              flexShrink: 0,
              justifyContent: 'space-between',
              marginBottom: '8px',
              color: TITLE,
              fontSize: FONT_LEAD,
            }}
          >
            <span>
              {mode ? `Vote: ${decodeHtmlEntities(heading)}` : 'Start a Vote'}
            </span>
            {!!mode && (
              <span>Time Left: {formatTime(Math.round(timeLeft))}</span>
            )}
          </div>
          {!!needs_ready && (
            <div style={{ color: SEAL_RED, marginBottom: '8px' }}>
              Ready up to vote.
            </div>
          )}
          <div className="Parchment__Scroll" style={{ flex: 1 }}>
            {!!note && (
              <div style={{ color: LOOSE_INK, marginBottom: '10px' }}>
                {note}
              </div>
            )}
            {!mode && <StartRows />}
            {wide && <Pools />}
            {!!mode &&
              !wide &&
              options.map((option) => (
                <PlainOption key={option.index} option={option} />
              ))}
          </div>
          {!!mode && !!is_admin && (
            <div style={{ display: 'flex', gap: '10px', paddingTop: '8px' }}>
              <InkButton style={{ flex: 1 }} onClick={() => act('cancel')}>
                Cancel Vote
              </InkButton>
              <InkButton style={{ flex: 1 }} onClick={() => act('end_early')}>
                End Vote Early
              </InkButton>
            </div>
          )}
        </ParchmentPage>
      </Window.Content>
    </Window>
  );
};

const StartRows = () => {
  const { act, data } = useBackend<Data>();

  return data.start.map((row) => (
    <div
      key={row.id}
      style={{ display: 'flex', gap: '8px', marginBottom: '6px' }}
    >
      <InkButton
        disabled={!row.can_start}
        style={{ flex: 1, padding: '6px 10px' }}
        onClick={() => act('start', { type: row.id })}
      >
        {row.name}
      </InkButton>
      {!!row.can_toggle && (
        <InkButton
          style={{ width: '120px' }}
          onClick={() => act('toggle', { type: row.id })}
        >
          {row.allowed ? 'Allowed' : 'Disallowed'}
        </InkButton>
      )}
    </div>
  ));
};

const PlainOption = (props: { option: Option }) => {
  const { act, data } = useBackend<Data>();
  const { index, name, votes } = props.option;
  const selected = data.selected === index;

  return (
    <button
      type="button"
      disabled={!data.can_vote}
      onClick={() => act('vote', { index })}
      style={{
        ...choiceButtonStyle(selected),
        display: 'flex',
        width: '100%',
        minHeight: '34px',
        alignItems: 'center',
        gap: '10px',
        margin: '0 0 6px',
        padding: '5px 12px',
        textAlign: 'left',
      }}
    >
      <span style={{ flex: 1 }}>{decodeHtmlEntities(name)}</span>
      <span style={{ visibility: selected ? 'visible' : 'hidden' }}>
        Your Vote
      </span>
      <span style={{ width: '80px', textAlign: 'right', color: INK_SOFT }}>
        {votes} votepwr
      </span>
    </button>
  );
};

const Pools = () => {
  const { pools, options } = useBackend<Data>().data;

  return pools.map(({ name, votes }) => {
    const theme = POOL_THEMES[name];
    const entries = options.filter((option) => option.pool === name);
    return (
      <div key={name} style={{ marginBottom: '12px' }}>
        <div
          style={{
            display: 'flex',
            justifyContent: 'space-between',
            marginBottom: '4px',
            color: tintedInk(theme.border),
          }}
        >
          <span>{name}</span>
          <span>{votes} votepwr</span>
        </div>
        <div
          style={{
            display: 'grid',
            gridTemplateColumns: `repeat(${Math.min(entries.length, 2)}, minmax(0, 1fr))`,
            gap: '8px',
          }}
        >
          {entries.map((option) => (
            <PoolOption key={option.index} option={option} theme={theme} />
          ))}
        </div>
      </div>
    );
  });
};

const PoolOption = (props: { option: Option; theme: PoolTheme }) => {
  const { act, data } = useBackend<Data>();
  const { option, theme } = props;
  const mult = option.mult ?? 1;
  const selected = data.selected === option.index;
  let reason = '';
  if (mult > 1) {
    reason = ' overdue bonus';
  } else if (mult < 1) {
    reason = ' won recently';
  }

  return (
    <button
      type="button"
      disabled={!data.can_vote}
      onClick={() => act('vote', { index: option.index })}
      style={{
        display: 'flex',
        flexDirection: 'column',
        minWidth: 0,
        padding: '8px 12px',
        border: `1px solid ${selected ? theme.title : theme.border}`,
        borderRadius: '2px',
        outline: selected ? `1px solid ${theme.title}` : undefined,
        background: theme.background,
        color: theme.title,
        font: 'inherit',
        lineHeight: 1.35,
        textAlign: 'left',
        textShadow: 'none',
        cursor: data.can_vote ? 'pointer' : 'default',
      }}
    >
      <Spread>
        <span>
          <b>{option.name}</b>{' '}
          <Tooltip content={option.details}>
            <span style={{ color: theme.meta }}>(?)</span>
          </Tooltip>
        </span>
        <span style={{ visibility: selected ? 'visible' : 'hidden' }}>
          Your Vote
        </span>
      </Spread>
      <span style={{ flex: 1, color: theme.meta }}>{option.desc}</span>
      <span style={{ margin: '4px 0' }}>
        {option.threats
          ?.map(({ name, count }) => `${name} x${count}`)
          .join(', ')}
      </span>
      <Spread>
        <span>{option.votes} votepwr</span>
        <span style={{ color: theme.meta }}>
          x{mult}
          {reason} ({option.cast} cast)
        </span>
      </Spread>
    </button>
  );
};

const Spread = (props: { children: ReactNode }) => (
  <span
    style={{ display: 'flex', justifyContent: 'space-between', gap: '8px' }}
  >
    {props.children}
  </span>
);
