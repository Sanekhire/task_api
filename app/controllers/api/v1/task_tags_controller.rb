module Api
  module V1
    class TaskTagsController < ApplicationController
      def create
        task = authorize scoped_tasks.find(params[:task_id]), :update?
        tag = Tag.find(params[:tag_id])
        Tags::Attach.new(task:, tag:).call
        render json: TaskSerializer.new(task.reload, include: %i[tags]).serializable_hash, status: :created
      end

      def destroy
        task = authorize scoped_tasks.find(params[:task_id]), :update?
        tag = Tag.find(params[:tag_id])
        Tags::Detach.new(task:, tag:).call
        render json: TaskSerializer.new(task.reload, include: %i[tags]).serializable_hash
      end

      private

      def scoped_tasks
        policy_scope(Task)
      end
    end
  end
end
