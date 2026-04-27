import { z } from 'zod';
import { Limits } from '../constants/limits';

export const phoneSchema = z
  .string()
  .regex(/^[6-9]\d{9}$/, 'Enter a valid 10-digit Indian mobile number');

export const otpSchema = z
  .string()
  .length(6, 'OTP must be 6 digits')
  .regex(/^\d{6}$/, 'OTP must be numeric');

export const hangoutDescriptionSchema = z
  .string()
  .min(5, 'Too short — tell people what you\'re up to')
  .max(Limits.DESCRIPTION_MAX_CHARS, `Keep it under ${Limits.DESCRIPTION_MAX_CHARS} characters`);

export const interestTagsSchema = z
  .array(z.string())
  .min(Limits.MIN_INTEREST_TAGS, `Pick at least ${Limits.MIN_INTEREST_TAGS} interests`)
  .max(Limits.MAX_INTEREST_TAGS, `Max ${Limits.MAX_INTEREST_TAGS} interests`);
