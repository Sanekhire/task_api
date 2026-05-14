module Api
  module V1
    class TaskEventsController < ApplicationController
      def index
        task_events = TaskEvents::WindowQuery.new(
          scope: scoped_task_events,
          from: params[:from],
          to: params[:to],
          statuses: params[:statuses]
        ).call
        render json: TaskEventSerializer.new(task_events).serializable_hash
      end

      def show
        task_event = authorize scoped_task_events.find(params[:id])
        render json: TaskEventSerializer.new(task_event).serializable_hash
      end

      def update
        task_event = authorize scoped_task_events.find(params[:id])
        task_event = TaskEvents::CreateOrUpdate.new(task_event:, attributes: task_event_attributes).call
        render json: TaskEventSerializer.new(task_event).serializable_hash
      end

      def status
        task_event = authorize scoped_task_events.find(params[:id]), :status?
        task_event = TaskEvents::ChangeStatus.new(task_event:, status: status_param).call
        render json: TaskEventSerializer.new(task_event).serializable_hash
      end

      private

      def scoped_task_events
        policy_scope(TaskEvent)
      end

      def task_event_attributes
        params.require(:task_event).permit(:title, :description, :scheduled_at)
      end

      def status_param
        params.require(:status)
      end
    end
  end
end
