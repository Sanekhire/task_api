module Api
  module V1
    class TasksController < ApplicationController
      def index
        tasks_scope = policy_scope(Task)
        TaskEvents::MaterializeMissed.new(user: current_user, scope: tasks_scope).call
        TaskEvents::MaterializeWindow.new(
          user: current_user,
          from: params[:from],
          to: params[:to],
          scope: tasks_scope
        ).call

        tasks = Tasks::WindowQuery.new(
          scope: tasks_scope,
          from: params[:from],
          to: params[:to],
          statuses: params[:statuses]
        ).call
        render json: TaskSerializer.new(tasks, include: %i[tags recurrence_rule task_events]).serializable_hash
      end

      def show
        task = authorize scoped_tasks.find(params[:id])
        render json: TaskSerializer.new(task, include: %i[tags recurrence_rule task_events]).serializable_hash
      end

      def create
        authorize Task
        task = Tasks::Create.new(
          user: current_user,
          attributes: task_attributes,
          recurrence_rule_attributes: recurrence_rule_attributes,
          tag_ids: tag_ids
        ).call
        render json: TaskSerializer.new(task, include: %i[tags recurrence_rule task_events]).serializable_hash,
               status: :created
      end

      def update
        task = authorize scoped_tasks.find(params[:id])
        task = Tasks::Update.new(
          task:,
          attributes: task_attributes.except(:status),
          recurrence_rule_attributes:
        ).call
        render json: TaskSerializer.new(task, include: %i[tags recurrence_rule task_events]).serializable_hash
      end

      def status
        task = authorize scoped_tasks.find(params[:id]), :status?
        task = Tasks::ChangeStatus.new(task:, status: status_param).call
        render json: TaskSerializer.new(task, include: %i[tags recurrence_rule task_events]).serializable_hash
      end

      def destroy
        task = authorize scoped_tasks.find(params[:id])
        if task.task_events.exists?
          task.update!(status: "archived")
          render json: TaskSerializer.new(task).serializable_hash
        else
          task.destroy!
          head :no_content
        end
      end

      private

      def scoped_tasks
        policy_scope(Task)
      end

      def task_attributes
        params.require(:task).permit(:title, :description, :scheduled_at, :status)
      end

      def recurrence_rule_attributes
        return unless params.dig(:task, :recurrence_rule)

        params.require(:task).require(:recurrence_rule).permit(
          :kind,
          :interval,
          :day_of_month,
          :parity,
          :starts_on,
          :ends_on,
          dates: []
        )
      end

      def tag_ids
        params.dig(:task, :tag_ids) || []
      end

      def status_param
        params.require(:status)
      end
    end
  end
end
