import React from 'react';
import { createNativeStackNavigator } from '@react-navigation/native-stack';
import type { MainStackParamList } from '../types/navigation';
import { Colors } from '../constants/theme';

import BottomTabNavigator from './BottomTabNavigator';
import HangoutDetailScreen from '../screens/feed/HangoutDetailScreen';
import CreateHangoutScreen from '../screens/feed/CreateHangoutScreen';
import PostedConfirmationScreen from '../screens/feed/PostedConfirmationScreen';
import JoinConfirmedScreen from '../screens/profile/JoinConfirmedScreen';
import GroupChatScreen from '../screens/chat/GroupChatScreen';
import MutualMatchScreen from '../screens/match/MutualMatchScreen';
import MatchChatScreen from '../screens/chat/MatchChatScreen';
import MyMatchesScreen from '../screens/match/MyMatchesScreen';
import MyHangoutsScreen from '../screens/profile/MyHangoutsScreen';
import EditProfileScreen from '../screens/profile/EditProfileScreen';
import SettingsScreen from '../screens/settings/SettingsScreen';
import BlockedUsersScreen from '../screens/settings/BlockedUsersScreen';
import ReportScreen from '../screens/settings/ReportScreen';
import PremiumUpgradeScreen from '../screens/premium/PremiumUpgradeScreen';
import PremiumWelcomeScreen from '../screens/premium/PremiumWelcomeScreen';
import NotificationsScreen from '../screens/notifications/NotificationsScreen';

const Stack = createNativeStackNavigator<MainStackParamList>();

export default function MainStack() {
  return (
    <Stack.Navigator
      screenOptions={{
        headerShown: false,
        contentStyle: { backgroundColor: Colors.background },
      }}
    >
      <Stack.Screen name="Tabs" component={BottomTabNavigator} />

      {/* Feed modals */}
      <Stack.Screen
        name="HangoutDetail"
        component={HangoutDetailScreen}
        options={{ presentation: 'modal' }}
      />
      <Stack.Screen
        name="CreateHangout"
        component={CreateHangoutScreen}
        options={{ presentation: 'fullScreenModal' }}
      />
      <Stack.Screen
        name="PostedConfirmation"
        component={PostedConfirmationScreen}
        options={{ presentation: 'modal' }}
      />

      {/* Chat */}
      <Stack.Screen name="JoinConfirmed" component={JoinConfirmedScreen} />
      <Stack.Screen name="GroupChat" component={GroupChatScreen} />
      <Stack.Screen name="MatchChat" component={MatchChatScreen} />

      {/* Match */}
      <Stack.Screen
        name="MutualMatch"
        component={MutualMatchScreen}
        options={{ presentation: 'modal' }}
      />
      <Stack.Screen name="MyMatches" component={MyMatchesScreen} />

      {/* Profile */}
      <Stack.Screen name="MyHangouts" component={MyHangoutsScreen} />
      <Stack.Screen name="EditProfile" component={EditProfileScreen} />

      {/* Settings */}
      <Stack.Screen name="Settings" component={SettingsScreen} />
      <Stack.Screen name="BlockedUsers" component={BlockedUsersScreen} />
      <Stack.Screen
        name="Report"
        component={ReportScreen}
        options={{ presentation: 'modal' }}
      />

      {/* Premium */}
      <Stack.Screen
        name="PremiumUpgrade"
        component={PremiumUpgradeScreen}
        options={{ presentation: 'modal' }}
      />
      <Stack.Screen name="PremiumWelcome" component={PremiumWelcomeScreen} />
    </Stack.Navigator>
  );
}
