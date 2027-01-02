import { decodeHtmlEntities } from 'tgui-core/string';

import { useBackend } from '../backend';
import { Window } from '../layouts';
import {
  FONT_LEAD,
  INK_SOFT,
  InkButton,
  LOOSE_INK,
  ParchmentPage,
  swatchStyle,
} from './common/parchment';

type Channel = {
  id: string;
  name: string;
  color: string;
  available: boolean;
};

type Data = {
  item: string | null;
  previews: string[];
  channels: Channel[];
};

export const DyeStation = () => {
  const { act, data } = useBackend<Data>();
  const { item, previews, channels } = data;

  return (
    <Window title="Dye Station" width={500} height={420}>
      <Window.Content>
        <ParchmentPage style={{ height: '100%', padding: '8px' }}>
          <div
            style={{
              height: '24px',
              overflow: 'hidden',
              color: LOOSE_INK,
              fontSize: FONT_LEAD,
              textAlign: 'center',
              textOverflow: 'ellipsis',
              textTransform: 'capitalize',
              whiteSpace: 'nowrap',
            }}
          >
            {item ? decodeHtmlEntities(item) : 'No Item Inserted'}
          </div>
          <div
            style={{
              flex: 1,
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              gap: '16px',
            }}
          >
            {previews.map((src) => (
              <img
                key={src}
                src={src}
                alt=""
                style={{
                  width: '160px',
                  height: '160px',
                  imageRendering: 'pixelated',
                  objectFit: 'contain',
                }}
              />
            ))}
          </div>
          <div className="Parchment__Sheet" style={{ margin: '8px 0' }}>
            <div className="Parchment__Rows">
              {channels.map((channel) => (
                <ChannelRow key={channel.id} channel={channel} />
              ))}
            </div>
          </div>
          <InkButton
            disabled={!item}
            style={{ padding: '4px 10px' }}
            onClick={() => act('eject')}
          >
            Eject Item
          </InkButton>
        </ParchmentPage>
      </Window.Content>
    </Window>
  );
};

const ChannelRow = (props: { channel: Channel }) => {
  const { act } = useBackend();
  const { id, name, color, available } = props.channel;
  const button = (label: string, action: string) => (
    <InkButton
      disabled={!available}
      style={{ padding: '2px 0', width: '66px' }}
      onClick={() => act(action, { channel: id })}
    >
      {label}
    </InkButton>
  );

  return (
    <div
      style={{
        display: 'flex',
        alignItems: 'center',
        gap: '6px',
        height: '40px',
        padding: '0 10px',
      }}
    >
      <span style={swatchStyle(available ? color : undefined, 22)} />
      <span style={{ flex: 1, color: available ? undefined : INK_SOFT }}>
        {name}
      </span>
      {button('Wheel', 'wheel')}
      {button('Preset', 'preset')}
      {button('Apply', 'apply')}
      {button('Remove', 'clear')}
    </div>
  );
};
