import { useState } from 'react';

import { useBackend } from '../backend';
import { Window } from '../layouts';
import {
  INK_SOFT,
  InkButton,
  ParchmentPage,
  swatchStyle,
  tocLinkStyle,
} from './common/parchment';

type Moss = { path: string; name: string; color: string | null; count: number };

type Data = {
  harvesting: boolean;
  public_stock: Moss[];
  hag_stock: Moss[] | null;
  can_travel: boolean;
  destinations: { ref: string; name: string }[] | null;
  travel_title: string;
  can_whisper: boolean;
};

const PLAIN_MOSS = '#656b45';

type Page = 'public' | 'hag' | 'travel';

export const Mossmother = () => {
  const { act, data } = useBackend<Data>();
  const { public_stock, hag_stock, can_travel, destinations } = data;
  const [page, setPage] = useState<Page>('public');
  const titles: Record<Page, string> = {
    public: 'Common Blossoms',
    hag: 'The Veil of Roots',
    travel: data.travel_title,
  };

  return (
    <Window title="The Mossmother" width={560} height={360}>
      <Window.Content>
        <ParchmentPage style={{ height: '100%', padding: '8px' }}>
          <div style={{ display: 'flex', height: '100%', gap: '8px' }}>
            <div
              className="Parchment__Sheet Parchment__Sheet--list"
              style={{ flex: '0 0 200px' }}
            >
              <RailLink
                active={page === 'public'}
                onClick={() => setPage('public')}
              >
                Reap Common Blossoms
              </RailLink>
              {!!hag_stock && (
                <RailLink
                  active={page === 'hag'}
                  onClick={() => setPage('hag')}
                >
                  Reap Mother's Blood
                </RailLink>
              )}
              {!!can_travel && (
                <RailLink
                  active={page === 'travel'}
                  onClick={() =>
                    destinations ? setPage('travel') : act('travel')
                  }
                >
                  Walk the Roots
                </RailLink>
              )}
              {!!data.can_whisper && (
                <RailLink active={false} onClick={() => act('whisper')}>
                  Whisper to the Roots
                </RailLink>
              )}
            </div>
            <div
              className="Parchment__Sheet Parchment__Sheet--list"
              style={{ flex: 1, minWidth: 0 }}
            >
              <div className="Parchment__Header">{titles[page]}</div>
              <div className="Parchment__Scroll">
                {page === 'public' && <Harvest stock={public_stock} />}
                {page === 'hag' && hag_stock && (
                  <Harvest stock={hag_stock} secret />
                )}
                {page === 'travel' &&
                  destinations?.map(({ ref, name }) => (
                    <button
                      key={ref}
                      type="button"
                      className="toc-link"
                      style={tocLinkStyle(false)}
                      onClick={() => act('teleport', { ref })}
                    >
                      {name}
                    </button>
                  ))}
              </div>
            </div>
          </div>
        </ParchmentPage>
      </Window.Content>
    </Window>
  );
};

const RailLink = (props: {
  active: boolean;
  children: string;
  onClick: () => void;
}) => (
  <button
    type="button"
    className="toc-link"
    style={{ ...tocLinkStyle(props.active), padding: '8px 12px' }}
    onClick={props.onClick}
  >
    {props.children}
  </button>
);

const Harvest = (props: { stock: Moss[]; secret?: boolean }) => {
  const { act, data } = useBackend<Data>();
  const { stock, secret } = props;

  return (
    <div className="Parchment__Rows">
      {stock.map(({ path, name, color, count }) => (
        <div
          key={path}
          style={{
            display: 'flex',
            alignItems: 'center',
            gap: '8px',
            height: '36px',
            padding: '0 12px',
          }}
        >
          <span style={swatchStyle(color || PLAIN_MOSS, 16)} />
          <span style={{ flex: 1 }}>{name}</span>
          <span style={{ width: '30px', color: INK_SOFT, textAlign: 'right' }}>
            {count}
          </span>
          <InkButton
            disabled={!count || data.harvesting}
            style={{ width: '80px' }}
            onClick={() => act('reap', { path, secret: !!secret })}
          >
            {count ? 'Reap' : 'Barren'}
          </InkButton>
        </div>
      ))}
    </div>
  );
};
