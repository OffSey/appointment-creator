import "./select.scss";
import React, { useEffect, useLayoutEffect, useRef, useState } from "react";
import { createPortal } from "react-dom";
import { Icon } from "@/components/Icon";

export interface SelectOption {
  value: string;
  label: string;
}

interface Props {
  value: string;
  options: SelectOption[];
  onChange: (value: string) => void;
  disabled?: boolean;
}

export const Select: React.FC<Props> = ({ value, options, onChange, disabled }) => {
  const [open, setOpen] = useState(false);
  const [menuRect, setMenuRect] = useState({ top: 0, left: 0, width: 0 });
  const rootRef = useRef<HTMLDivElement>(null);
  const triggerRef = useRef<HTMLButtonElement>(null);

  useEffect(() => {
    const handleClickOutside = (e: MouseEvent) => {
      if (
        rootRef.current && !rootRef.current.contains(e.target as Node) &&
        !(e.target as HTMLElement).closest(".custom-select-menu")
      ) {
        setOpen(false);
      }
    };
    window.addEventListener("click", handleClickOutside);
    return () => window.removeEventListener("click", handleClickOutside);
  }, []);

  useLayoutEffect(() => {
    if (!open || !triggerRef.current) return;
    const rect = triggerRef.current.getBoundingClientRect();
    setMenuRect({ top: rect.bottom + 4, left: rect.left, width: rect.width });
  }, [open]);

  const current = options.find((option) => option.value === value);

  return (
    <div className={`custom-select${disabled ? " disabled" : ""}`} ref={rootRef}>
      <button
        ref={triggerRef}
        type="button"
        className={`custom-select-trigger${open ? " open" : ""}`}
        onClick={() => !disabled && setOpen((prev) => !prev)}
      >
        <span>{current?.label ?? value}</span>
        <Icon name="chevronRight" size={10} className="custom-select-chevron" />
      </button>

      {open &&
        createPortal(
          <div
            className="custom-select-menu"
            style={{ top: menuRect.top, left: menuRect.left, width: menuRect.width }}
          >
            {options.map((option) => (
              <div
                key={option.value}
                className={`custom-select-option${option.value === value ? " selected" : ""}`}
                onClick={() => {
                  onChange(option.value);
                  setOpen(false);
                }}
              >
                {option.label}
              </div>
            ))}
          </div>,
          document.body
        )}
    </div>
  );
};
