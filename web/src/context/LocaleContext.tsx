import React, { createContext, useContext, useMemo, useState } from "react";
import type { LocaleTable } from "@/types";

interface LocaleContextValue {
  setLocale: (table: LocaleTable) => void;
  t: (key: string, ...args: (string | number)[]) => string;
}

const LocaleContext = createContext<LocaleContextValue>({
  setLocale: () => {},
  t: (key) => key,
});

function resolve(table: LocaleTable | null, key: string, args: (string | number)[]): string {
  if (!table) return key;

  const parts = key.split(".");
  let current: unknown = table;

  for (const part of parts) {
    if (current && typeof current === "object" && part in (current as Record<string, unknown>)) {
      current = (current as Record<string, unknown>)[part];
    } else {
      return `[missing key: ${key}]`;
    }
  }

  if (typeof current !== "string") return `[invalid value: ${key}]`;

  let index = 0;
  return current.replace(/%[sd]/g, () => {
    const value = args[index];
    index += 1;
    return value !== undefined ? String(value) : "";
  });
}

export const LocaleProvider: React.FC<{ initial?: LocaleTable; children: React.ReactNode }> = ({ initial, children }) => {
  const [table, setTable] = useState<LocaleTable | null>(initial ?? null);

  const value = useMemo<LocaleContextValue>(() => ({
    setLocale: (next) => setTable(next),
    t: (key, ...args) => resolve(table, key, args),
  }), [table]);

  return <LocaleContext.Provider value={value}>{children}</LocaleContext.Provider>;
};

export const useLocale = () => useContext(LocaleContext);
