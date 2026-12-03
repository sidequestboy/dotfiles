# One kitty session per OS window.
#
#   kitten sessions.py pick  -> choose a saved session. Focuses it if already open,
#                               otherwise loads it into the current OS window (if it
#                               is a fresh, empty one) or into a new OS window.
#   kitten sessions.py save  -> save the tabs of the current OS window as a session.
#                               Prompt is pre-filled with the current session name, so
#                               Enter updates it and typing a new name saves a copy.

import os

from kittens.tui.handler import result_handler
from kitty.boss import Boss
from kitty.fast_data_types import add_timer, get_options, set_os_window_title
from kitty.session import (
    append_to_session_history,
    create_sessions,
    has_session_extension,
    parse_save_as_options_spec_args,
    seen_session_paths,
    session_arg_to_name,
    switch_to_session,
)
from kitty.tabs import TabManager

SESSIONS_DIR = os.path.expanduser('~/.local/share/kitty/sessions')
SAVE_OPTIONS = ['--save-only', '--use-foreground-process']


def main(args: list[str]) -> str:
    return ''


def session_of(tm: TabManager) -> str:
    if tm.created_in_session_name:
        return tm.created_in_session_name
    tab = tm.active_tab
    if tab is None:
        return ''
    w = tab.active_window
    return (w.created_in_session_name if w else '') or tab.created_in_session_name


def path_for(name: str) -> str:
    return seen_session_paths.get(name) or os.path.join(SESSIONS_DIR, f'{name}.kitty-session')


def adopt(tm: TabManager, name: str, path: str) -> None:
    tm.created_in_session_name = name
    for tab in tm:
        tab.created_in_session_name = name
        for w in tab:
            w.created_in_session_name = name
    seen_session_paths[name] = path
    append_to_session_history(name)
    set_os_window_title(tm.os_window_id, name)
    tm.mark_tab_bar_dirty()


def is_fresh(tm: TabManager) -> bool:
    if session_of(tm) or len(tm.tabs) != 1:
        return False
    windows = list(tm.tabs[0])
    return len(windows) == 1 and windows[0].at_prompt and not windows[0].child_is_remote


def list_sessions() -> dict[str, str]:
    ans: dict[str, str] = {}
    try:
        with os.scandir(SESSIONS_DIR) as it:
            for e in it:
                if e.is_file() and has_session_extension(e.name):
                    ans[session_arg_to_name(e.path)] = e.path
    except FileNotFoundError:
        pass
    return ans


def load(boss: Boss, name: str, path: str) -> None:
    if switch_to_session(boss, name, only_if_actual_windows_present=True):
        return
    current = boss.active_tab_manager
    into_current = current is not None and is_fresh(current)
    old_tab = current.active_tab if into_current and current else None
    try:
        sessions = [s for s in create_sessions(get_options(), default_session=path) if s.num_of_windows_in_definition]
    except Exception as e:
        boss.show_error('Failed to load session', f'Could not load {path}:\n{e}')
        return
    for i, s in enumerate(sessions):
        s.session_name = name
        if i == 0 and into_current and current is not None:
            current.add_tabs_from_session(s, name)
            tm = current
        else:
            tm = boss.os_window_map[boss.add_os_window(s)]
        adopt(tm, name, path)
    if old_tab is not None:
        boss.close_tab_no_confirm(old_tab)
    switch_to_session(boss, name)


def pick(boss: Boss) -> None:
    sessions = list_sessions()
    if not sessions:
        boss.show_error('No saved sessions', f'Save one with ctrl+a>shift+s. Sessions live in {SESSIONS_DIR}')
        return
    active = set(boss.all_loaded_session_names) | {tm.created_in_session_name for tm in boss.all_tab_managers}
    names = sorted(sessions, key=lambda n: (n not in active, n.lower()))
    entries = [(n, f'{"●" if n in active else " "} {n}') for n in names]

    def chosen(name: str | None) -> None:
        if name:
            load(boss, name, sessions[name])

    boss.choose_entry('Select a session (● = open)', entries, chosen)


def save(boss: Boss) -> None:
    tm = boss.active_tab_manager
    if tm is None:
        return
    current = session_of(tm)

    def do_save(name: str) -> None:
        name = name.strip().replace('/', '-')
        if not name:
            return
        path = path_for(name) if name == current else os.path.join(SESSIONS_DIR, f'{name}.kitty-session')
        opts = parse_save_as_options_spec_args(list(SAVE_OPTIONS))[0]
        lines = tm.serialize_state_as_session(path, None, opts, is_first=True)
        if not lines:
            boss.show_error('Nothing to save', 'This OS window has no windows that can be saved')
            return
        from kitty.config import atomic_save

        os.makedirs(os.path.dirname(path), exist_ok=True)
        atomic_save(('\n'.join(lines) + '\n').encode(), path)
        adopt(tm, name, path)
        set_os_window_title(tm.os_window_id, f'{name} — saved ✓')
        add_timer(lambda _: set_os_window_title(tm.os_window_id, name), 1.5, False)

    boss.get_line(
        'Save the tabs in this OS window as a session.\nPress Enter to update the current session, or type a new name.',
        do_save,
        prompt='Session name: ',
        initial_value=current,
        window_title='Save session',
    )


@result_handler(no_ui=True)
def handle_result(args: list[str], answer: str, target_window_id: int, boss: Boss) -> None:
    action = args[1] if len(args) > 1 else 'pick'
    if action == 'save':
        save(boss)
    else:
        pick(boss)
