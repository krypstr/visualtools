import type { InterestTag, InterestCategory } from '../types/models';

const tag = (
  id: string,
  label: string,
  emoji: string,
  category: InterestCategory,
): InterestTag => ({ id, label, emoji, category });

export const INTEREST_TAGS: InterestTag[] = [
  // Food & Drinks
  tag('street_food', 'Street Food', '🌮', 'food_drinks'),
  tag('cafe_hopping', 'Café Hopping', '☕', 'food_drinks'),
  tag('boba_tea', 'Boba Tea', '🧋', 'food_drinks'),
  tag('fine_dining', 'Fine Dining', '🍽️', 'food_drinks'),
  tag('rooftop_bars', 'Rooftop Bars', '🍹', 'food_drinks'),
  tag('brunch', 'Brunch', '🥞', 'food_drinks'),

  // Nightlife
  tag('clubbing', 'Clubbing', '🪩', 'nightlife'),
  tag('live_music', 'Live Music', '🎤', 'nightlife'),
  tag('comedy_shows', 'Comedy Shows', '🎭', 'nightlife'),
  tag('rooftop_parties', 'Rooftop Parties', '🌃', 'nightlife'),

  // Fitness
  tag('gym_rat', 'Gym', '🏋️', 'fitness'),
  tag('yoga', 'Yoga', '🧘', 'fitness'),
  tag('running', 'Running', '🏃', 'fitness'),
  tag('cycling', 'Cycling', '🚴', 'fitness'),
  tag('martial_arts', 'Martial Arts', '🥋', 'fitness'),

  // Arts & Culture
  tag('art_galleries', 'Art Galleries', '🖼️', 'arts_culture'),
  tag('theatre', 'Theatre', '🎭', 'arts_culture'),
  tag('photography', 'Photography', '📸', 'arts_culture'),
  tag('street_art', 'Street Art', '🎨', 'arts_culture'),
  tag('museums', 'Museums', '🏛️', 'arts_culture'),

  // Gaming
  tag('video_games', 'Video Games', '🎮', 'gaming'),
  tag('board_games', 'Board Games', '♟️', 'gaming'),
  tag('esports', 'Esports', '🕹️', 'gaming'),
  tag('arcades', 'Arcades', '👾', 'gaming'),

  // Music
  tag('concerts', 'Concerts', '🎵', 'music'),
  tag('vinyl_records', 'Vinyl Records', '🎶', 'music'),
  tag('music_production', 'Music Production', '🎧', 'music'),
  tag('open_mics', 'Open Mics', '🎼', 'music'),

  // Sports
  tag('cricket', 'Cricket', '🏏', 'sports'),
  tag('football', 'Football', '⚽', 'sports'),
  tag('badminton', 'Badminton', '🏸', 'sports'),
  tag('basketball', 'Basketball', '🏀', 'sports'),
  tag('swimming', 'Swimming', '🏊', 'sports'),

  // Study & Work
  tag('study_sessions', 'Study Sessions', '📚', 'study_work'),
  tag('coworking', 'Coworking', '💻', 'study_work'),
  tag('hackathons', 'Hackathons', '⚙️', 'study_work'),
  tag('networking', 'Networking', '🤝', 'study_work'),

  // Shopping
  tag('thrift_shopping', 'Thrift Shopping', '👗', 'shopping'),
  tag('sneakers', 'Sneakers', '👟', 'shopping'),
  tag('flea_markets', 'Flea Markets', '🛍️', 'shopping'),

  // Travel & Explore
  tag('day_trips', 'Day Trips', '🚂', 'travel_explore'),
  tag('street_walks', 'Street Walks', '🗺️', 'travel_explore'),
  tag('hidden_gems', 'Hidden Gems', '💎', 'travel_explore'),
  tag('heritage_spots', 'Heritage Spots', '🏰', 'travel_explore'),

  // Tech
  tag('startups', 'Startups', '🚀', 'tech'),
  tag('ai_ml', 'AI / ML', '🤖', 'tech'),
  tag('dev_meetups', 'Dev Meetups', '👨‍💻', 'tech'),

  // Movies & Shows
  tag('movies', 'Movies', '🎬', 'movies_shows'),
  tag('anime', 'Anime', '⛩️', 'movies_shows'),
  tag('kdrama', 'K-Drama', '📺', 'movies_shows'),
  tag('web_series', 'Web Series', '🍿', 'movies_shows'),
];

export const INTEREST_CATEGORIES: { id: InterestCategory; label: string; emoji: string }[] = [
  { id: 'food_drinks', label: 'Food & Drinks', emoji: '🍜' },
  { id: 'nightlife', label: 'Nightlife', emoji: '🌃' },
  { id: 'fitness', label: 'Fitness', emoji: '💪' },
  { id: 'arts_culture', label: 'Arts & Culture', emoji: '🎨' },
  { id: 'gaming', label: 'Gaming', emoji: '🎮' },
  { id: 'music', label: 'Music', emoji: '🎵' },
  { id: 'sports', label: 'Sports', emoji: '🏅' },
  { id: 'study_work', label: 'Study & Work', emoji: '📚' },
  { id: 'shopping', label: 'Shopping', emoji: '🛍️' },
  { id: 'travel_explore', label: 'Travel & Explore', emoji: '🗺️' },
  { id: 'tech', label: 'Tech', emoji: '💻' },
  { id: 'movies_shows', label: 'Movies & Shows', emoji: '🎬' },
];

export const INTEREST_MAP = Object.fromEntries(
  INTEREST_TAGS.map((t) => [t.id, t]),
) as Record<string, InterestTag>;

export const INTERESTS_BY_CATEGORY = INTEREST_CATEGORIES.map((cat) => ({
  ...cat,
  tags: INTEREST_TAGS.filter((t) => t.category === cat.id),
}));
