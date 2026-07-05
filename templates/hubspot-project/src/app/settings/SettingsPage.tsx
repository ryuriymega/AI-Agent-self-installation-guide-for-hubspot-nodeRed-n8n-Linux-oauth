import { EmptyState, Text } from '@hubspot/ui-extensions';
import {
  hubspot,
  ExtensionPointApiActions,
  SettingsContext,
} from '@hubspot/ui-extensions';

interface SettingsExtensionProps {
  context: SettingsContext;
  actions: ExtensionPointApiActions<'settings'>;
}

hubspot.extend<'settings'>(({ context, actions }: SettingsExtensionProps) => (
  <SettingsPage context={context} actions={actions} />
));

const SettingsPage = ({ context: _context, actions: _actions }: SettingsExtensionProps) => (
  <EmptyState title="Node-RED settings" layout="horizontal" imageName="building">
    <Text>
      Runtime configuration is managed on the Linux host through systemd
      environment files and the Node-RED flow.
    </Text>
  </EmptyState>
);
