class Ticket < ApplicationRecord
  SLA_HOURS = { urgent: 4, high: 8, medium: 24, low: 72 }.freeze

  # open só vai para in_progress, ou seja, um ticket só sai de Aberto quando alguém assume.
  TRANSITIONS = {
    open: %i[in_progress],
    in_progress: %i[waiting_customer resolved],
    waiting_customer: %i[in_progress resolved],
    resolved: %i[in_progress]
  }.freeze

  belongs_to :customer, class_name: "User"
  belongs_to :agent, class_name: "User", optional: true
  has_many :comments, dependent: :destroy

  broadcasts_refreshes

  enum :status, { open: "open", in_progress: "in_progress", waiting_customer: "waiting_customer", resolved: "resolved" }, default: :open, validate: true
  enum :priority, { urgent: "urgent", high: "high", medium: "medium", low: "low" }, validate: true

  validates :title, :description, presence: true
  validate :status_transition_allowed, on: :update, if: :status_changed?

  scope :active, -> { where.not(status: :resolved) }
  scope :sla_breached, -> { active.where(sla_due_at: ...Time.current) }
  scope :visible_to, ->(user) { user.agent? ? all : where(customer: user) }
  scope :in_tab, ->(tab) { (tab == "resolved" ? resolved : active).order(:sla_due_at) }

  before_create :set_sla_due_at
  before_save :track_resolved_at, if: :status_changed?

  def self.sla_due_at_for(priority, from: Time.current)
    from + SLA_HOURS.fetch(priority.to_sym).hours
  end

  def self.human_status(status)
    I18n.t("tickets.statuses.#{status}", default: status.to_s)
  end

  def self.human_priority(priority)
    I18n.t("tickets.priorities.#{priority}")
  end

  def next_statuses
    TRANSITIONS.fetch(status.to_sym).map(&:to_s)
  end

  # Resolvido: compara a data em que resolveu com o prazo, e a hora atual deixa de importar.
  # Ativo: depois do prazo estoura; nos últimos 25% da janela (25% incluído) fica em risco.
  def sla_state
    if resolved_at
      resolved_at <= sla_due_at ? :met : :missed
    elsif Time.current > sla_due_at
      :breached
    elsif sla_due_at - Time.current <= sla_window * 0.25
      :at_risk
    else
      :on_track
    end
  end

  def assign!(agent)
    update!(agent: agent, status: :in_progress)
  end

  def move_to(new_status, agent:)
    if open? && new_status.to_s == "in_progress"
      update(agent: agent, status: :in_progress)
    else
      update(status: new_status)
    end
  end

  def sla_label
    case sla_state
    when :met, :missed then I18n.t("tickets.sla.#{sla_state}")
    when :breached then I18n.t("tickets.sla.breached", duration: sla_duration(Time.current - sla_due_at))
    else I18n.t("tickets.sla.due", duration: sla_duration(sla_due_at - Time.current))
    end
  end

  private
    def sla_duration(seconds)
      minutes = (seconds / 60).floor
      days, minutes = minutes.divmod(24 * 60)
      hours, minutes = minutes.divmod(60)

      if days.positive?
        I18n.t("tickets.sla.duration.days", days:, hours:)
      elsif hours.positive?
        I18n.t("tickets.sla.duration.hours", hours:, minutes:)
      else
        I18n.t("tickets.sla.duration.minutes", minutes:)
      end
    end

    def status_transition_allowed
      from, to = status_change
      errors.add(:status, :invalid) unless TRANSITIONS.fetch(from.to_sym).include?(to.to_sym)
    end

    def track_resolved_at
      self.resolved_at = resolved? ? Time.current : nil
    end

    def sla_window
      SLA_HOURS.fetch(priority.to_sym).hours
    end

    # O created_at ainda é nil no before_create. O `||=` respeita um created_at
    # vindo de fora, para o seed conseguir criar tickets que já nascem estourados.
    def set_sla_due_at
      self.created_at ||= Time.current
      self.sla_due_at = self.class.sla_due_at_for(priority, from: created_at)
    end
end
