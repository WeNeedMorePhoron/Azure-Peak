import { Button } from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';

import { useBackend } from '../backend';
import { Window } from '../layouts';
import {
  ParchmentPage,
  ParchmentProgressBar,
  SEAL_AMBER,
  SEAL_RED,
} from './common/parchment';

type Data = {
  message?: string;
  living: string;
  ghost: string;
  antag: string;
  roles: { name: string; minutes: number; hours: string; antag: BooleanLike }[];
  admin_view: BooleanLike;
};

export const Playtime = () => {
  const { act, data } = useBackend<Data>();
  const { message, living, ghost, antag, roles = [], admin_view } = data;
  const longest = roles[0]?.minutes ?? 0;

  const total = (label: string, hours: string) => (
    <div
      className="Parchment__Field"
      style={{ justifyContent: 'space-between' }}
    >
      <span>{label}</span>
      <b>{hours}h</b>
    </div>
  );

  return (
    <Window width={480} height={600}>
      <Window.Content>
        <ParchmentPage style={{ height: '100%', padding: '10px' }}>
          <div
            className="Parchment__Sheet Parchment__Card"
            style={{ flex: 'none' }}
          >
            {message ?? (
              <>
                {total('Living', living)}
                {total('Ghost', ghost)}
                {total('Antagonist', antag)}
              </>
            )}
            {!!admin_view && (
              <div style={{ paddingTop: '10px' }}>
                <Button onClick={() => act('toggle_exempt')}>
                  Toggle Exempt Status
                </Button>
              </div>
            )}
          </div>
          {!message && (
            <div
              className="Parchment__Sheet Parchment__Sheet--list"
              style={{ flex: '0 1 auto', minHeight: 0 }}
            >
              <div className="Parchment__Header">Roles</div>
              <div className="Parchment__Scroll Parchment__Rows">
                {roles.map((role) => (
                  <div key={role.name} style={{ padding: '4px 12px' }}>
                    <div
                      style={{
                        display: 'flex',
                        justifyContent: 'space-between',
                      }}
                    >
                      <span>{role.name}</span>
                      <b>{role.hours}h</b>
                    </div>
                    <ParchmentProgressBar
                      value={role.minutes}
                      max={longest}
                      color={role.antag ? SEAL_RED : SEAL_AMBER}
                    />
                  </div>
                ))}
                {!roles.length && (
                  <div style={{ padding: '6px 12px' }}>
                    No tracked role playtime yet.
                  </div>
                )}
              </div>
            </div>
          )}
        </ParchmentPage>
      </Window.Content>
    </Window>
  );
};
