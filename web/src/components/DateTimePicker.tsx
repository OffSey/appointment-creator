import "./dateTimePicker.scss";
import React, { useEffect, useRef, useState } from "react";
import { Icon } from "@/components/Icon";
import { Select } from "@/components/Select";

interface Props {
  value: string;
  onChange: (isoLocal: string) => void;
  placeholder?: string;
}

const pad = (n: number) => String(n).padStart(2, "0");

function toIsoLocal(date: Date, hour: number, minute: number): string {
  return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}T${pad(hour)}:${pad(minute)}`;
}

function parseValue(value: string): { date: Date; hour: number; minute: number } | null {
  if (!value) return null;
  const [datePart, timePart] = value.split("T");
  if (!datePart) return null;
  const [year, month, day] = datePart.split("-").map(Number);
  const [hour, minute] = (timePart ?? "00:00").split(":").map(Number);
  return { date: new Date(year, month - 1, day), hour: hour ?? 0, minute: minute ?? 0 };
}

const WEEKDAYS = ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"];

export const DateTimePicker: React.FC<Props> = ({ value, onChange, placeholder }) => {
  const [open, setOpen] = useState(false);
  const rootRef = useRef<HTMLDivElement>(null);
  const parsed = parseValue(value);
  const [viewMonth, setViewMonth] = useState(() => parsed?.date ?? new Date());
  const [hour, setHour] = useState(parsed?.hour ?? 12);
  const [minute, setMinute] = useState(parsed?.minute ?? 0);

  useEffect(() => {
    const handleClickOutside = (e: MouseEvent) => {
      if (rootRef.current && !rootRef.current.contains(e.target as Node)) {
        setOpen(false);
      }
    };
    window.addEventListener("click", handleClickOutside);
    return () => window.removeEventListener("click", handleClickOutside);
  }, []);

  const daysInMonth = new Date(viewMonth.getFullYear(), viewMonth.getMonth() + 1, 0).getDate();
  const firstWeekday = (new Date(viewMonth.getFullYear(), viewMonth.getMonth(), 1).getDay() + 6) % 7;
  const today = new Date();
  today.setHours(0, 0, 0, 0);

  const cells: (number | null)[] = [];
  for (let i = 0; i < firstWeekday; i++) cells.push(null);
  for (let d = 1; d <= daysInMonth; d++) cells.push(d);

  const selectDay = (day: number) => {
    const date = new Date(viewMonth.getFullYear(), viewMonth.getMonth(), day);
    onChange(toIsoLocal(date, hour, minute));
  };

  const changeTime = (nextHour: number, nextMinute: number) => {
    setHour(nextHour);
    setMinute(nextMinute);
    if (parsed) {
      onChange(toIsoLocal(parsed.date, nextHour, nextMinute));
    }
  };

  const monthLabel = viewMonth.toLocaleDateString(undefined, { month: "long", year: "numeric" });

  const displayValue = parsed
    ? `${pad(parsed.date.getDate())}/${pad(parsed.date.getMonth() + 1)}/${parsed.date.getFullYear()} ${pad(parsed.hour)}:${pad(parsed.minute)}`
    : "";

  return (
    <div className="dtp-root" ref={rootRef}>
      <button type="button" className="dtp-trigger" onClick={() => setOpen((prev) => !prev)}>
        <Icon name="calendar" size={13} />
        <span className={displayValue ? "" : "dtp-placeholder"}>{displayValue || placeholder}</span>
      </button>

      {open && (
        <div className="dtp-panel">
          <div className="dtp-month-nav">
            <button type="button" onClick={() => setViewMonth(new Date(viewMonth.getFullYear(), viewMonth.getMonth() - 1, 1))}>
              <Icon name="chevronLeft" size={11} />
            </button>
            <span>{monthLabel}</span>
            <button type="button" onClick={() => setViewMonth(new Date(viewMonth.getFullYear(), viewMonth.getMonth() + 1, 1))}>
              <Icon name="chevronRight" size={11} />
            </button>
          </div>

          <div className="dtp-weekdays">
            {WEEKDAYS.map((w) => (
              <span key={w}>{w}</span>
            ))}
          </div>

          <div className="dtp-grid">
            {cells.map((day, idx) => {
              if (day === null) return <span key={`empty-${idx}`} />;
              const cellDate = new Date(viewMonth.getFullYear(), viewMonth.getMonth(), day);
              const isPast = cellDate < today;
              const isSelected =
                parsed && parsed.date.getFullYear() === cellDate.getFullYear() &&
                parsed.date.getMonth() === cellDate.getMonth() && parsed.date.getDate() === day;

              return (
                <button
                  type="button"
                  key={day}
                  disabled={isPast}
                  className={`dtp-day${isSelected ? " selected" : ""}`}
                  onClick={() => selectDay(day)}
                >
                  {day}
                </button>
              );
            })}
          </div>

          <div className="dtp-time-row">
            <div className="dtp-time-select">
              <Select
                value={String(hour)}
                options={Array.from({ length: 24 }, (_, i) => i).map((h) => ({ value: String(h), label: pad(h) }))}
                onChange={(v) => changeTime(Number(v), minute)}
              />
            </div>
            <span>:</span>
            <div className="dtp-time-select">
              <Select
                value={String(minute)}
                options={Array.from({ length: 12 }, (_, i) => i * 5).map((m) => ({ value: String(m), label: pad(m) }))}
                onChange={(v) => changeTime(hour, Number(v))}
              />
            </div>
          </div>
        </div>
      )}
    </div>
  );
};
