import { type BooleanLike, classes } from 'tgui-core/react';
import { decodeHtmlEntities } from 'tgui-core/string';

import { useBackend } from '../backend';
import { Window } from '../layouts';
import {
  INK_FAINT,
  INK_SOFT,
  InkButton,
  ParchmentPage,
} from './common/parchment';

type Slot = {
  label: string;
  item: string | null;
  obscured: BooleanLike;
  action: string;
  slot: string | number | null;
  hand: number | null;
};

type Data = {
  loot: { label: string; filter: string }[];
  groups: Slot[][];
};

export const StripMenu = () => {
  const { act, data } = useBackend<Data>();
  const { loot, groups } = data;

  return (
    <Window width={320} height={690}>
      <Window.Content>
        <ParchmentPage style={{ height: '100%', padding: '8px' }}>
          {loot.length > 0 && (
            <div
              style={{
                display: 'flex',
                flexWrap: 'wrap',
                gap: '5px',
                marginBottom: '6px',
              }}
            >
              {loot.map(({ label, filter }, index) => (
                <InkButton
                  key={filter}
                  style={{ flex: index ? 1 : '1 0 100%', padding: '2px' }}
                  onClick={() => act('loot', { filter })}
                >
                  {label}
                </InkButton>
              ))}
            </div>
          )}
          <div
            className="Parchment__Sheet Parchment__Sheet--list"
            style={{ flex: 1, minHeight: 0 }}
          >
            <div className="Parchment__Scroll">
              {groups.map((slots, index) => (
                <div
                  key={index}
                  style={{
                    padding: '3px 0',
                    borderTop: index ? `1px solid ${INK_FAINT}` : undefined,
                  }}
                >
                  {slots.map((slot, row) => (
                    <SlotRow key={row} slot={slot} />
                  ))}
                </div>
              ))}
            </div>
          </div>
        </ParchmentPage>
      </Window.Content>
    </Window>
  );
};

const SlotRow = (props: { slot: Slot }) => {
  const { act } = useBackend();
  const { label, item, obscured, action, slot, hand } = props.slot;
  const name = item && decodeHtmlEntities(item);

  return (
    <button
      type="button"
      className={classes([!obscured && 'toc-link'])}
      disabled={!!obscured}
      title={name || undefined}
      onClick={() => act(action, { slot, hand })}
      style={{
        display: 'flex',
        width: '100%',
        height: '23px',
        alignItems: 'center',
        gap: '8px',
        padding: '0 10px',
        border: 'none',
        background: 'transparent',
        font: 'inherit',
        color: 'inherit',
        textAlign: 'left',
        cursor: obscured ? 'default' : 'pointer',
      }}
    >
      <span
        style={{
          flex: '0 0 84px',
          color: INK_SOFT,
          textTransform: 'capitalize',
        }}
      >
        {label}
      </span>
      <span
        style={{
          flex: 1,
          minWidth: 0,
          overflow: 'hidden',
          textOverflow: 'ellipsis',
          whiteSpace: 'nowrap',
          color: name ? undefined : INK_FAINT,
          fontStyle: obscured ? 'italic' : undefined,
        }}
      >
        {obscured ? 'Obscured' : name || 'Nothing'}
      </span>
    </button>
  );
};
