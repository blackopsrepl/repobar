# frozen_string_literal: true

require "json"

module RepoBar
  module Runtime
    module Waybar
      module_function

      def render(config_path, out: $stdout)
        config = Core::Config.load_config(config_path)
        snapshot = State.read_snapshot(config)
        out.puts(JSON.generate(payload(config, snapshot)))
      end

      def payload(config, snapshot, now = Time.now)
        if snapshot.nil?
          return {
            text: "...",
            tooltip: "RepoBar is waiting for cached GitHub data.\nMiddle click: refresh",
            class: %w[repobar loading]
          }
        end

        # The cached chip's age and stale flag describe the instant it was written.
        repos = Array(snapshot[:repositories])
        summary = Presenter.summary_view(config, snapshot, repos, now)
        chip = Presenter.chip_view(summary, repos)
        {
          text: summary[:stale] ? "stale · #{chip[:text]}" : chip[:text],
          tooltip: Array(chip[:tooltipLines]).join("\n"),
          class: Array(chip[:classes]).uniq
        }
      end
    end
  end
end
