import { useBackend } from '../backend';
import { Window } from '../layouts';
import { InkButton, ParchmentPage } from './common/parchment';
import { type Slot, SlotGroups } from './StripMenu';

type Data = { groups: Slot[][]; facing: string };

export const MannequinFitting = () => {
  const { act, data } = useBackend<Data>();
  const { groups, facing } = data;

  const rows = groups.reduce((total, group) => total + group.length, 0);

  return (
    <Window title="Mannequin Fitting" width={320} height={rows * 23 + 140}>
      <Window.Content>
        <ParchmentPage style={{ height: '100%', padding: '8px' }}>
          <div
            className="Parchment__Sheet Parchment__Sheet--list"
            style={{ flex: 1, minHeight: 0 }}
          >
            <div className="Parchment__Scroll">
              <SlotGroups groups={groups} />
            </div>
          </div>
          <InkButton
            style={{ marginTop: '8px', padding: '4px 10px' }}
            onClick={() => act('turn')}
          >
            Turn Mannequin (Facing {facing})
          </InkButton>
        </ParchmentPage>
      </Window.Content>
    </Window>
  );
};
