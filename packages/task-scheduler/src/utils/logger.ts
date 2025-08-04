import winston from 'winston';
import { loggerConfig } from '../config';

// Create a custom format that doesn't include the default metadata
const simpleFormat = winston.format.printf(({ level, message, ...rest }) => {
  // Filter out service and timestamp from the metadata
  const { service, timestamp, ...metadata } = rest;

  // Only add metadata if there's actually something to add
  const metadataStr = Object.keys(metadata).length ?
    ` ${JSON.stringify(metadata)}` : '';

  return `${level}: ${message}${metadataStr}`;
});

// Create a Winston logger
const logger = winston.createLogger({
  level: loggerConfig.level,
  format: winston.format.combine(
    winston.format.timestamp(),
    winston.format.json()
  ),
  defaultMeta: { service: 'task-scheduler' },
  transports: [],
});

// Always add console transport to avoid "no transports" warning
logger.add(new winston.transports.Console({
  format: winston.format.combine(
    winston.format.colorize(),
    simpleFormat
  ),
}));

export default logger; 