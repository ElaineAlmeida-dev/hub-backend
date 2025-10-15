class Api::V1::Admin::DashboardController < Api::V1::BaseController
  before_action :require_admin

  # GET /api/v1/admin/dashboard
  def index
    dashboard_data = {
      total_users: User.count,
      active_users: User.active.count,
      users_by_role: users_by_role_stats,
      recent_registrations: recent_registrations,
      system_stats: system_stats,
      recent_activity: recent_activity
    }

    render_success(dashboard_data, 'Dashboard data retrieved')
  end

  # GET /api/v1/admin/dashboard/stats
  def stats
    stats_data = {
      users: {
        total: User.count,
        active: User.active.count,
        inactive: User.where(active: false).count,
        by_role: users_by_role_stats,
        growth: user_growth_stats
      },
      system: system_stats,
      performance: performance_stats
    }

    render_success(stats_data, 'Statistics retrieved')
  end

  # GET /api/v1/admin/dashboard/recent-activity
  def recent_activity
    activity_data = {
      recent_logins: recent_logins,
      recent_registrations: recent_registrations,
      system_events: system_events
    }

    render_success(activity_data, 'Recent activity retrieved')
  end

  private

  def users_by_role_stats
    User.group(:role).count.transform_keys(&:to_s)
  end

  def recent_registrations
    User.recent.limit(10).map do |user|
      {
        id: user.id,
        name: user.name,
        email: user.email,
        role: user.role,
        created_at: user.created_at.iso8601
      }
    end
  end

  def recent_logins
    User.where.not(last_login_at: nil)
        .order(last_login_at: :desc)
        .limit(10)
        .map do |user|
      {
        id: user.id,
        name: user.name,
        email: user.email,
        last_login_at: user.last_login_at.iso8601
      }
    end
  end

  def system_stats
    {
      rails_version: Rails.version,
      ruby_version: RUBY_VERSION,
      environment: Rails.env,
      uptime: calculate_uptime,
      memory_usage: memory_usage,
      database_size: database_size
    }
  end

  def user_growth_stats
    {
      today: User.where(created_at: Date.current.all_day).count,
      this_week: User.where(created_at: 1.week.ago..Time.current).count,
      this_month: User.where(created_at: 1.month.ago..Time.current).count,
      this_year: User.where(created_at: 1.year.ago..Time.current).count
    }
  end

  def performance_stats
    {
      average_response_time: calculate_average_response_time,
      error_rate: calculate_error_rate,
      active_sessions: calculate_active_sessions
    }
  end

  def system_events
    # This would typically come from an audit log or event system
    []
  end

  def calculate_uptime
    if File.exist?('tmp/restart.txt')
      Time.current - File.mtime('tmp/restart.txt')
    else
      'unknown'
    end
  end

  def memory_usage
    # Basic memory usage calculation
    if RUBY_PLATFORM.include?('linux')
      begin
        memory_info = File.read('/proc/self/status')
        vm_rss = memory_info.match(/VmRSS:\s+(\d+)\s+kB/)
        vm_rss ? (vm_rss[1].to_i / 1024.0).round(2) : nil
      rescue
        nil
      end
    else
      nil
    end
  end

  def database_size
    # SQLite specific - would need different logic for other databases
    if Rails.env.development?
      begin
        db_file = Rails.root.join('storage', 'development.sqlite3')
        File.size(db_file) / 1024.0 / 1024.0 if File.exist?(db_file)
      rescue
        nil
      end
    else
      nil
    end
  end

  def calculate_average_response_time
    # This would typically come from monitoring/metrics system
    nil
  end

  def calculate_error_rate
    # This would typically come from error tracking system
    nil
  end

  def calculate_active_sessions
    # This would typically come from session store
    nil
  end
end

