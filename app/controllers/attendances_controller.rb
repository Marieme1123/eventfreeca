class AttendancesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_event
  before_action :require_not_owner!
  before_action :require_not_already_attending!
  before_action :require_event_owner_for_index!, only: [:index]

  def index
    @attendances = @event.attendances.includes(:user)
  end

  def new
    # affiche le formulaire de paiement
  end

  def create
    if @event.is_free?
      Attendance.create!(user: current_user, event: @event)
      redirect_to @event, notice: "Tu as rejoint l'événement !"
    else
      charge_stripe
    end
  end

  private

  def set_event
    @event = Event.find(params[:event_id])
  end

  def require_not_owner!
    if @event.user == current_user
      redirect_to @event, alert: "Tu es l'organisateur de cet événement."
    end
  end

  def require_not_already_attending!
    if current_user.attended_events.include?(@event)
      redirect_to @event, alert: "Tu participes déjà à cet événement."
    end
  end

  def require_event_owner_for_index!
    unless @event.user == current_user
      redirect_to root_path, alert: "Accès interdit."
    end
  end

  def charge_stripe
    charge = Stripe::Charge.create(
      amount: @event.price,
      currency: "eur",
      source: params[:stripeToken],
      description: "Inscription à #{@event.title}"
    )

    current_user.update(stripe_id: charge.id) if current_user.stripe_id.blank?

    Attendance.create!(
      user: current_user,
      event: @event,
      stripe_charge_id: charge.id
    )

    redirect_to @event, notice: "Paiement réussi ! Tu participes à l'événement 🎉"

  rescue Stripe::CardError => e
    redirect_to new_event_attendance_path(@event), alert: e.message
  end
end