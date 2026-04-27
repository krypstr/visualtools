import { StatusBar } from 'expo-status-bar';
import App from './src/app/index';

export default function Root() {
  return (
    <>
      <StatusBar style="light" />
      <App />
    </>
  );
}
