import type { City } from '../types/models';

export const CITIES: Record<string, City> = {
  mumbai: {
    id: 'mumbai',
    name: 'Mumbai',
    displayName: 'Mumbai, MH',
    geoBounds: { north: 19.2707, south: 18.8937, east: 73.0533, west: 72.7756 },
    timezone: 'Asia/Kolkata',
    active: true,
  },
  delhi_ncr: {
    id: 'delhi_ncr',
    name: 'Delhi NCR',
    displayName: 'Delhi NCR',
    geoBounds: { north: 28.8814, south: 28.4043, east: 77.3501, west: 76.8462 },
    timezone: 'Asia/Kolkata',
    active: true,
  },
};

export const CITY_LIST: City[] = Object.values(CITIES);
