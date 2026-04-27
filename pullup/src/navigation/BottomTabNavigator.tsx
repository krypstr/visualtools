import React from 'react';
import { createBottomTabNavigator } from '@react-navigation/bottom-tabs';
import { View, Text, StyleSheet } from 'react-native';
import type { BottomTabParamList } from '../types/navigation';
import { Colors, Typography } from '../constants/theme';

import HomeScreen from '../screens/feed/HomeScreen';
import MatchScreen from '../screens/match/MatchScreen';
import NotificationsScreen from '../screens/notifications/NotificationsScreen';
import ProfileScreen from '../screens/profile/ProfileScreen';

const Tab = createBottomTabNavigator<BottomTabParamList>();

const ICONS: Record<keyof BottomTabParamList, { active: string; inactive: string }> = {
  Feed: { active: '🔥', inactive: '🔥' },
  Match: { active: '✨', inactive: '✨' },
  Notifications: { active: '🔔', inactive: '🔔' },
  Profile: { active: '👤', inactive: '👤' },
};

export default function BottomTabNavigator() {
  return (
    <Tab.Navigator
      screenOptions={({ route }) => ({
        headerShown: false,
        tabBarStyle: styles.tabBar,
        tabBarActiveTintColor: Colors.primary,
        tabBarInactiveTintColor: Colors.textMuted,
        tabBarLabelStyle: styles.tabLabel,
        tabBarIcon: ({ focused }) => {
          const icon = ICONS[route.name as keyof BottomTabParamList];
          return (
            <View style={[styles.iconWrap, focused && styles.iconWrapActive]}>
              <Text style={styles.iconText}>{focused ? icon.active : icon.inactive}</Text>
            </View>
          );
        },
      })}
    >
      <Tab.Screen name="Feed" component={HomeScreen} options={{ tabBarLabel: 'Pullup' }} />
      <Tab.Screen name="Match" component={MatchScreen} options={{ tabBarLabel: 'Match' }} />
      <Tab.Screen
        name="Notifications"
        component={NotificationsScreen}
        options={{ tabBarLabel: 'Alerts' }}
      />
      <Tab.Screen name="Profile" component={ProfileScreen} options={{ tabBarLabel: 'You' }} />
    </Tab.Navigator>
  );
}

const styles = StyleSheet.create({
  tabBar: {
    backgroundColor: Colors.surface,
    borderTopColor: Colors.surfaceBorder,
    borderTopWidth: 1,
    height: 80,
    paddingBottom: 16,
    paddingTop: 8,
  },
  tabLabel: {
    fontSize: Typography.xs,
    fontWeight: Typography.medium,
    marginTop: 2,
  },
  iconWrap: {
    width: 36,
    height: 36,
    alignItems: 'center',
    justifyContent: 'center',
    borderRadius: 10,
  },
  iconWrapActive: {
    backgroundColor: Colors.surfaceElevated,
  },
  iconText: {
    fontSize: 20,
  },
});
